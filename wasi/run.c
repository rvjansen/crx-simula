#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "rxas.h"
#include "rxbin.h"
#include "rxvml.h"

static unsigned char library[] = {
#include "library.inc"
};

int main(void) {
    Assembler_Context s = {0};
    s.file_name = "main.rxas";
    size_t size = 0, capacity = 65536;
    s.buff = malloc(capacity);
    while (s.buff) {
        size_t n = fread(s.buff + size, 1, capacity - size, stdin);
        size += n;
        if (!n) break;
        if (size == capacity) {
            if (capacity >= 64 * 1024 * 1024) return 2;
            capacity *= 2;
            s.buff = realloc(s.buff, capacity);
        }
    }
    if (!s.buff || !size || ferror(stdin)) return 2;
    s.buff[size] = 0;
    s.buff_end = s.buff + size;
    if (rxasinbf(&s) || rxaspars(&s)) {
        rxasperr(&s);
        return 1;
    }

    // Mirror rxasoutf, keeping the RXBIN image in memory for rxlean.
    module_file m;
    init_module(&m);
    m.name = m.description = s.file_name;
    m.header.name_size = m.header.description_size = strlen(s.file_name) + 1;
    m.header.instruction_size = s.binary.inst_size;
    m.header.constant_size = s.binary.const_size;
    m.header.globals = s.binary.globals;
    m.header.meta_head = s.meta_head;
    m.header.proc_head = s.proc_head;
    m.header.expose_head = s.expose_head;
    m.instructions = s.binary.binary;
    m.constant = s.binary.const_pool;
    char *image = NULL;
    size_t length = 0;
    FILE *stream = open_memstream(&image, &length);
    if (!stream || write_module(&m, stream) || fclose(stream)) {
        fprintf(stderr, "Cannot encode RXBIN: %s\n", rxbin_last_error());
        return 1;
    }
    rxvml_context *vm = rxvml_create(NULL, 0);
    if (!vm || rxvml_load_module_buffer(vm, image, length) <= 0 ||
        rxvml_load_module_buffer(vm, library, sizeof library) <= 0) {
        fprintf(stderr, "Cannot load RXBIN: %s\n", rxbin_last_error());
        return 1;
    }
    const char *args[] = {"main"};
    int status = 0;
    if (rxvml_run(vm, 1, args, &status)) {
        const char *error = NULL;
        rxvml_last_error(vm, &error);
        fprintf(stderr, "%s\n", error ? error : "Execution failed");
        status = 1;
    }
    rxvml_destroy(vm);
    free(image);
    return status;
}
