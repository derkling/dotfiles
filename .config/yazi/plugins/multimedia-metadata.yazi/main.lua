local M = {}

local function get_metadata(url, mime, ext)
	local output = nil

	-- Images: Use exiftool for comprehensive EXIF, camera, lens, GPS, dimensions
	if mime:find("^image/") or ext:match("^(jpg|jpeg|png|gif|webp|tiff|tif|heic|heif|raw|cr2|nef|arw|dng|svg|bmp|ico|psd|avif|jxl)$") then
		local child = Command("exiftool")
			:arg(url)
			:stdout(Command.PIPED)
			:stderr(Command.PIPED)
			:spawn()
		if child then
			local out = child:wait_with_output()
			if out and out.status.success and #out.stdout > 0 then
				output = out.stdout
			end
		end
	-- Videos and Audio: Use mediainfo for detailed container, video stream, and audio stream info
	elseif mime:find("^video/") or mime:find("^audio/") or ext:match("^(mp4|mkv|avi|mov|webm|flv|wmv|ts|m4v|3gp|mpg|mpeg|vob|ogv|mp3|flac|wav|ogg|m4a|aac|opus|wma|aiff|ape)$") then
		local child = Command("mediainfo")
			:arg(url)
			:stdout(Command.PIPED)
			:stderr(Command.PIPED)
			:spawn()
		if child then
			local out = child:wait_with_output()
			if out and out.status.success and #out.stdout > 0 then
				output = out.stdout
			end
		end

		-- Fallback to ffprobe if mediainfo produced no output
		if not output then
			local child2 = Command("ffprobe")
				:args({ "-v", "error", "-show_format", "-show_streams", url })
				:stdout(Command.PIPED)
				:stderr(Command.PIPED)
				:spawn()
			if child2 then
				local out = child2:wait_with_output()
				if out and out.status.success and #out.stdout > 0 then
					output = out.stdout
				end
			end
		end

		-- Fallback to exiftool
		if not output then
			local child3 = Command("exiftool")
				:arg(url)
				:stdout(Command.PIPED)
				:stderr(Command.PIPED)
				:spawn()
			if child3 then
				local out = child3:wait_with_output()
				if out and out.status.success and #out.stdout > 0 then
					output = out.stdout
				end
			end
		end
	-- PDFs: Use pdfinfo (fallback: exiftool)
	elseif mime == "application/pdf" or ext == "pdf" then
		local child = Command("pdfinfo")
			:arg(url)
			:stdout(Command.PIPED)
			:stderr(Command.PIPED)
			:spawn()
		if child then
			local out = child:wait_with_output()
			if out and out.status.success and #out.stdout > 0 then
				output = out.stdout
			end
		end

		if not output then
			local child2 = Command("exiftool")
				:arg(url)
				:stdout(Command.PIPED)
				:stderr(Command.PIPED)
				:spawn()
			if child2 then
				local out = child2:wait_with_output()
				if out and out.status.success and #out.stdout > 0 then
					output = out.stdout
				end
			end
		end
	-- Generic fallback for any other file
	else
		local child = Command("exiftool")
			:arg(url)
			:stdout(Command.PIPED)
			:stderr(Command.PIPED)
			:spawn()
		if child then
			local out = child:wait_with_output()
			if out and out.status.success and #out.stdout > 0 then
				output = out.stdout
			end
		end
	end

	return output
end

function M:peek(job)
	local url = tostring(job.file.url)
	local mime = job.mime or ""
	local ext = url:match("%.([^%.]+)$")
	ext = ext and ext:lower() or ""

	local output = get_metadata(url, mime, ext)

	if not output or #output == 0 then
		ya.preview_widget(job, ui.Text("No metadata available"):area(job.area))
		return
	end

	local lines = {}
	local skip = job.skip or 0
	local count = 0
	local height = job.area.h

	for line in output:gmatch("[^\r\n]+") do
		if count >= skip and #lines < height then
			if line:match("^%s*[%w%s]+%s*$") and not line:find(":") then
				-- Section header (e.g. MediaInfo: "General", "Video", "Audio")
				table.insert(lines, ui.Line {
					ui.Span(line):bold():underline()
				})
			elseif line:find(":") then
				local key, val = line:match("^(.-):%s*(.*)$")
				if key and val then
					table.insert(lines, ui.Line {
						ui.Span(key .. ": "):bold(),
						ui.Span(val)
					})
				else
					table.insert(lines, ui.Line(line))
				end
			else
				table.insert(lines, ui.Line(line))
			end
		end
		count = count + 1
	end

	ya.preview_widget(job, ui.Text(lines):area(job.area):wrap(ui.Wrap.YES))
end

function M:seek(job)
	local h = cx.active.current.hovered
	if h and h.url == job.file.url then
		local step = ya.clamp(-1, job.units, 1)
		ya.emit("peek", { math.max(0, cx.active.preview.skip + step), only_if = job.file.url })
	end
end

function M:fetch(job)
	return 1
end

return M
