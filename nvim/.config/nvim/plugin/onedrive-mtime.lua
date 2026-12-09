-- onedrive-mtime.lua
--
-- OneDrive on macOS resets a file's modification time a few seconds after
-- each save, without changing its contents. Neovim then warns
-- "WARNING: The file has been changed since reading it!!!" on the next :w
-- (and W12 "File has changed..." when it rechecks the file).
--
-- For files under ~/Library/CloudStorage, this:
--   * remembers each file's contents and timestamp when Neovim reads or writes it;
--   * skips the "file changed" warning when the contents on disk are unchanged;
--   * puts back the timestamp Neovim expects just before saving, so :w doesn't prompt.
-- If the contents on disk really changed (a colleague's edit synced down, say),
-- Neovim warns exactly as before.
--
-- Install: save as ~/.config/nvim/plugin/onedrive-mtime.lua and restart Neovim.
-- Remove: delete the file.

local ok, ffi = pcall(require, "ffi")
if not ok then
  return
end

pcall(ffi.cdef, [[
  typedef struct { long sec; long nsec; } onedrive_timespec;
  int onedrive_utimensat(int fd, const char *path, const onedrive_timespec times[2], int flag) __asm__("utimensat");
]])
local AT_FDCWD = ffi.os == "OSX" and -2 or -100

local pattern = vim.fn.expand("~") .. "/Library/CloudStorage/*"
local group = vim.api.nvim_create_augroup("onedrive-mtime", { clear = true })

-- buffer number -> { sec, nsec, data }: the file as Neovim last read or wrote it
local saved = {}

local function read(path)
  local f = io.open(path, "rb")
  if not f then
    return nil
  end
  local data = f:read("*a")
  f:close()
  return data
end

local function remember(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  local st = vim.uv.fs_stat(path)
  saved[buf] = st and { sec = st.mtime.sec, nsec = st.mtime.nsec, data = read(path) } or nil
end

-- True when only the timestamp of the buffer's file changed since Neovim last saw it.
local function only_time_changed(buf)
  local s = saved[buf]
  if not s or s.data == nil then
    return false
  end
  local path = vim.api.nvim_buf_get_name(buf)
  local st = vim.uv.fs_stat(path)
  if not st or (st.mtime.sec == s.sec and st.mtime.nsec == s.nsec) then
    return false
  end
  return read(path) == s.data, path, st
end

local function set_mtime(path, atime, sec, nsec)
  return pcall(function()
    local t = ffi.new("onedrive_timespec[2]")
    t[0].sec, t[0].nsec = atime.sec, atime.nsec
    t[1].sec, t[1].nsec = sec, nsec
    return ffi.C.onedrive_utimensat(AT_FDCWD, path, t, 0) == 0
  end)
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  group = group,
  pattern = pattern,
  callback = function(ev)
    remember(ev.buf)
  end,
})

-- After Neovim reloads a changed file, remember the new version.
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = group,
  pattern = pattern,
  callback = function(ev)
    if not vim.bo[ev.buf].modified then
      remember(ev.buf)
    end
  end,
})

-- Skip the W11/W12 warning when OneDrive only touched the timestamp.
vim.api.nvim_create_autocmd("FileChangedShell", {
  group = group,
  pattern = pattern,
  callback = function(ev)
    local reason = vim.v.fcs_reason
    if reason ~= "deleted" and reason ~= "mode" and only_time_changed(ev.buf) then
      vim.v.fcs_choice = ""
    else
      vim.v.fcs_choice = "ask"
    end
  end,
})

-- Just before saving, put back the timestamp Neovim expects, so :w doesn't prompt.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  pattern = pattern,
  callback = function(ev)
    local same, path, st = only_time_changed(ev.buf)
    if same then
      local s = saved[ev.buf]
      set_mtime(path, st.atime, s.sec, s.nsec)
    end
  end,
})

vim.api.nvim_create_autocmd("BufUnload", {
  group = group,
  pattern = pattern,
  callback = function(ev)
    saved[ev.buf] = nil
  end,
})
