local function build_asm()
  local source = vim.fn.expand("%:p")
  local basename = vim.fn.expand("%:t:r")
  local cwd = vim.fn.getcwd()

  local formats = {
    { label = "Flat raw binary (MS-DOS, embedded, ...)", value = "bin" },
    { label = "Intel Hex encoded flat binary", value = "ith" },
    { label = "Motorola S-records encoded flat binary", value = "srec" },
    { label = "Linux a.out", value = "aout" },
    { label = "NetBSD/FreeBSD a.out", value = "aoutb" },
    { label = "COFF (i386)", value = "coff" },
    { label = "ELF32 (i386)", value = "elf32" },
    { label = "ELF64 (x86-64)", value = "elf64" },
    { label = "ELFx32 (x86-64)", value = "elfx32" },
    { label = "as86 (bin86/dev86)", value = "as86" },
    { label = "Intel/Microsoft OMF", value = "obj" },
    { label = "Win32 PE (i386)", value = "win32" },
    { label = "Win64 PE (x86-64)", value = "win64" },
    { label = "IEEE-695 object format", value = "ieee" },
    { label = "Mach-O i386 (macOS)", value = "macho32" },
    { label = "Mach-O x86-64 (macOS)", value = "macho64" },
    { label = "Debug trace format", value = "dbg" },
    { label = 'Legacy alias for "elf32"', value = "elf" },
    { label = 'Legacy alias for "macho32"', value = "macho" },
    { label = 'Legacy alias for "win32"', value = "win" },
  }

  vim.ui.select(formats, {
    prompt = "Select NASM format:",
    format_item = function(item)
      return string.format("%-12s %s", item.value, item.label)
    end,
  }, function(choice)
    if not choice then
      return
    end

    local format = choice.value

    vim.ui.input({
      prompt = "Build directory:",
      default = cwd .. "/build",
    }, function(dir)
      if not dir or dir == "" then
        return
      end

      vim.fn.mkdir(dir, "p")

      local obj_ext = (
        format == "bin" or
        format == "ith" or
        format == "srec"
      ) and "" or ".o"

      local obj = dir .. "/" .. basename .. obj_ext
      local exe = dir .. "/" .. basename

      local linker = nil
      local ld_flags = ""

      if format == "elf32" then
        linker = "ld"
        ld_flags = "-m elf_i386"
      elseif format == "elf64" then
        linker = "ld"
        ld_flags = "-m elf_x86_64"
      elseif format == "elfx32" then
        linker = "ld"
        ld_flags = "-m elf32_x86_64"
      elseif format == "win32" then
        linker = "lld-link"
        exe = exe .. ".exe"
      elseif format == "win64" then
        linker = "lld-link"
        exe = exe .. ".exe"
      elseif format == "macho32" or format == "macho64" then
        linker = "ld"
      end

      vim.cmd("write")

      local cmd

      if linker then
        cmd = string.format(
          "nasm -f %s %s -o %s && %s %s %s -o %s",
          format,
          vim.fn.shellescape(source),
          vim.fn.shellescape(obj),
          linker,
          ld_flags,
          vim.fn.shellescape(obj),
          vim.fn.shellescape(exe)
        )
      else
        -- raw binary formats don't need linking
        cmd = string.format(
          "nasm -f %s %s -o %s",
          format,
          vim.fn.shellescape(source),
          vim.fn.shellescape(obj)
        )
      end

      vim.notify("Building...", vim.log.levels.INFO)

      vim.fn.jobstart(cmd, {
        stdout_buffered = true,
        stderr_buffered = true,

        on_stdout = function(_, data)
          if data and #data > 0 then
            local msg = table.concat(data, "\n")
            if msg:gsub("%s+", "") ~= "" then
              vim.schedule(function()
                vim.notify(msg, vim.log.levels.INFO)
              end)
            end
          end
        end,

        on_stderr = function(_, data)
          if data and #data > 0 then
            local msg = table.concat(data, "\n")
            if msg:gsub("%s+", "") ~= "" then
              vim.schedule(function()
                vim.notify(msg, vim.log.levels.ERROR)
              end)
            end
          end
        end,

        on_exit = function(_, code)
          vim.schedule(function()
            if code == 0 then
              vim.notify(
                "Build successful:\n" .. exe,
                vim.log.levels.INFO
              )
            else
              vim.notify(
                "Build failed",
                vim.log.levels.ERROR
              )
            end
          end)
        end,
      })
    end)
  end)
end

vim.keymap.set("n", "<localleader>so", build_asm, {
  buffer = true,
  desc = "Assemble and link ASM file",
})
