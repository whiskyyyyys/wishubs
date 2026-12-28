-- wishub loader | https://github.com/whiskyyyyys/wishubs
-- Fetches wishub.enc, decrypts it (ChaCha20, "WSU1" header: magic + 12-byte nonce),
-- and runs the payload through loadstring. No plaintext source is shipped.

local REPO = "whiskyyyyys/wishubs"
local PAYLOAD_URL = "https://raw.githubusercontent.com/" .. REPO .. "/main/wishub.enc"
local COMMIT_API = "https://api.github.com/repos/" .. REPO .. "/commits/main"
local KEY_HEX = "847cccdaef1b748b10e5594b792707b392a7eefacbc8748d439fb21008cb90ca"
local MAGIC = "WSU1"
local HEADER = 16 -- 4 magic + 12 nonce
local MASK = 0xFFFFFFFF

local bxor = bit32.bxor
local band = bit32.band
local rotl = bit32.lrotate

local function quarterRound(w, a, b, c, d)
	local wa, wb, wc, wd = w[a], w[b], w[c], w[d]
	wa = band(wa + wb, MASK); wd = rotl(bxor(wd, wa), 16)
	wc = band(wc + wd, MASK); wb = rotl(bxor(wb, wc), 12)
	wa = band(wa + wb, MASK); wd = rotl(bxor(wd, wa), 8)
	wc = band(wc + wd, MASK); wb = rotl(bxor(wb, wc), 7)
	w[a], w[b], w[c], w[d] = wa, wb, wc, wd
end

local function chachaBlock(k, n0, n1, n2, counter, out)
	local w = {
		0x61707865, 0x3320646E, 0x79622D32, 0x6B206574,
		k[1], k[2], k[3], k[4], k[5], k[6], k[7], k[8],
		counter, n0, n1, n2,
	}
	local s = table.clone(w)
	for _ = 1, 10 do
		quarterRound(w, 1, 5, 9, 13); quarterRound(w, 2, 6, 10, 14)
		quarterRound(w, 3, 7, 11, 15); quarterRound(w, 4, 8, 12, 16)
		quarterRound(w, 1, 6, 11, 16); quarterRound(w, 2, 7, 12, 13)
		quarterRound(w, 3, 8, 9, 14); quarterRound(w, 4, 5, 10, 15)
	end
	for i = 1, 16 do
		-- buffer.writeu32 is native-endian (little-endian on every Roblox target)
		buffer.writeu32(out, (i - 1) * 4, band(w[i] + s[i], MASK))
	end
end

local function decrypt(blob)
	local total = buffer.len(blob)
	if total < HEADER or buffer.readstring(blob, 0, 4) ~= MAGIC then
		error("wishub: invalid payload header", 0)
	end

	local keyBuf = buffer.create(32)
	for i = 0, 31 do
		buffer.writeu8(keyBuf, i, tonumber(string.sub(KEY_HEX, i * 2 + 1, i * 2 + 2), 16))
	end
	local k = table.create(8)
	for i = 1, 8 do
		k[i] = buffer.readu32(keyBuf, (i - 1) * 4)
	end
	local n0 = buffer.readu32(blob, 4)
	local n1 = buffer.readu32(blob, 8)
	local n2 = buffer.readu32(blob, 12)

	-- Header layout: 4-byte magic | 12-byte nonce. Ciphertext starts at byte 16,
	-- ChaCha block counter starts at 1 and increments per 64-byte block.
	local bodyLen = total - HEADER
	local out = buffer.create(bodyLen)
	local ks = buffer.create(64)
	local counter = 1
	local pos = 0
	while pos + 64 <= bodyLen do
		chachaBlock(k, n0, n1, n2, counter, ks)
		local inOff = HEADER + pos
		for j = 0, 15 do
			local off = j * 4
			buffer.writeu32(
				out,
				pos + off,
				bxor(buffer.readu32(blob, inOff + off), buffer.readu32(ks, off))
			)
		end
		pos += 64
		counter += 1
	end
	if pos < bodyLen then
		chachaBlock(k, n0, n1, n2, counter, ks)
		local inOff = HEADER + pos
		for j = 0, bodyLen - pos - 1 do
			buffer.writeu8(out, pos + j, bxor(buffer.readu8(blob, inOff + j), buffer.readu8(ks, j)))
		end
	end
	return buffer.tostring(out)
end

--@execute
local httpGet = game.HttpGet or game.HttpGetAsync
local function fetchString(url)
	local ok, body = pcall(httpGet, game, url)
	if ok and type(body) == "string" and #body > 0 then
		return body
	end
	return nil
end

-- Resolve the current main SHA first: raw.githubusercontent's branch path is
-- CDN-cached for a few minutes after a push, the commit-pinned path is not.
local url = PAYLOAD_URL .. "?t=" .. tostring(os.time())
local okCommit, commitBody = pcall(function()
	return game:GetService("HttpService"):JSONDecode(fetchString(COMMIT_API .. "?t=" .. tostring(os.time())) or "{}")
end)
if okCommit and type(commitBody) == "table" and type(commitBody.sha) == "string" and #commitBody.sha == 40 then
	local pinned = fetchString(
		"https://raw.githubusercontent.com/" .. REPO .. "/" .. commitBody.sha .. "/wishub.enc"
	)
	if pinned and #pinned >= HEADER then
		url = nil
		local blob = pinned
		local source = decrypt(buffer.fromstring(blob))
		local compile = loadstring or load
		local chunk, compileErr = compile(source, "=wishub")
		if not chunk then
			error("wishub: bad payload: " .. tostring(compileErr), 0)
		end
		chunk()
		return
	end
end

local blobStr = fetchString(url)
if type(blobStr) ~= "string" or #blobStr < HEADER then
	error("wishub: empty payload response", 0)
end
local source = decrypt(buffer.fromstring(blobStr))
local compile = loadstring or load
local chunk, compileErr = compile(source, "=wishub")
if not chunk then
	error("wishub: bad payload: " .. tostring(compileErr), 0)
end
chunk()
