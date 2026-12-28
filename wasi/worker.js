// WASI Preview 1 subset used by the two command modules. No host files.
async function execute(binary, input) {
  let memory, position = 0, length = 0
  // Keep stdout and stderr in memory. WebKit can fail reading worker Blobs
  // on local pages, and RXAS needs no text conversion between stages.
  const output = {buffer: new Uint8Array(4096), size: 0}
  const errors = {buffer: new Uint8Array(1024), size: 0}
  const bytes = () => new Uint8Array(memory.buffer)
  const view = () => new DataView(memory.buffer)
  const put = (p, value) => view().setUint32(p, value, true)
  const exit = {}
  const wasi = {
    args_sizes_get(n, size) { put(n, 1); put(size, 5); return 0 },
    args_get(argv, p) { put(argv, p); bytes().set([115,105,109,99,0], p); return 0 },
    environ_sizes_get(n, size) { put(n, 0); put(size, 0); return 0 },
    environ_get() { return 0 },
    clock_time_get(id, precision, p) {
      const ms = id === 0 ? Date.now() : performance.now()
      view().setBigUint64(p, BigInt(Math.floor(ms * 1e6)), true)
      return 0
    },
    fd_fdstat_get(fd, p) {
      if (fd > 2) return 8
      bytes().fill(0, p, p + 24)
      bytes()[p] = 2
      return 0
    },
    fd_seek() { return 70 },
    fd_close() { return 0 },
    fd_read(fd, ptr, count, result) {
      if (fd !== 0) return 8
      const start = position
      for (let i = 0; i < count && position < input.length; i++, ptr += 8) {
        const n = Math.min(input.length - position, view().getUint32(ptr + 4, true))
        bytes().set(input.subarray(position, position + n), view().getUint32(ptr, true))
        position += n
      }
      put(result, position - start)
      return 0
    },
    fd_write(fd, ptr, count, result) {
      if (fd !== 1 && fd !== 2) return 8
      let written = 0
      for (let i = 0; i < count; i++, ptr += 8) {
        const p = view().getUint32(ptr, true), n = view().getUint32(ptr + 4, true)
        length += n
        if (length > 32 * 1024 * 1024) throw Error('Output exceeds 32 MiB')
        const stream = fd === 1 ? output : errors
        const end = stream.size + n
        if (end > stream.buffer.length) {
          const larger = new Uint8Array(Math.max(end, stream.buffer.length * 2))
          larger.set(stream.buffer)
          stream.buffer = larger
        }
        stream.buffer.set(bytes().subarray(p, p + n), stream.size)
        stream.size = end
        written += n
      }
      put(result, written)
      return 0
    },
    proc_exit(code) { exit.code = code; throw exit }
  }
  const {instance} = await WebAssembly.instantiate(binary, {wasi_snapshot_preview1: wasi})
  memory = instance.exports.memory
  try { instance.exports._start() } catch (e) { if (e !== exit) throw e }
  const stdout = output.buffer.subarray(0, output.size)
  if (exit.code) {
    const decoder = new TextDecoder()
    const stderr = decoder.decode(errors.buffer.subarray(0, errors.size))
    throw Error(stderr + decoder.decode(stdout) || 'Exit ' + exit.code)
  }
  return stdout
}

onmessage = async ({data}) => {
  try {
    const assembly = await execute(data.compiler, new TextEncoder().encode(data.source))
    postMessage({stage: 'Running'})
    const result = await execute(data.runner, assembly)
    postMessage({output: new TextDecoder().decode(result)})
  } catch (e) { postMessage({error: e.message}) }
}
