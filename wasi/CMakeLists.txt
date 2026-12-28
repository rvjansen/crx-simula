cmake_minimum_required(VERSION 3.24)
project(simrun C)
set(BUILD_TESTING OFF CACHE BOOL "")
set(CREXX_VM_CAP_CLOCK ON CACHE BOOL "")
add_compile_definitions(_XOPEN_SOURCE=700)
add_subdirectory("${CREXX_SOURCE}/ports/single-threaded" vm EXCLUDE_FROM_ALL)
set(a "${CREXX_SOURCE}/assembler")
add_executable(simrun run.c unsupported.c
    ${a}/rxaslib.c ${a}/rxastoke.c ${a}/rxaseror.c ${a}/rxasassm.c
    ${a}/rxas_boot_scan.c ${a}/rxas_boot_parse.c
    ${CREXX_SOURCE}/binutils/rxopmeta.c ${CREXX_SOURCE}/binutils/rxjtable.c)
target_link_libraries(simrun PRIVATE rxlean_lib)
target_include_directories(simrun PRIVATE "${CMAKE_CURRENT_BINARY_DIR}")
set_target_properties(simrun PROPERTIES SUFFIX ".wasm")
target_link_options(simrun PRIVATE -sPURE_WASI=1 -sALLOW_MEMORY_GROWTH=1 -sSTACK_SIZE=2097152)
