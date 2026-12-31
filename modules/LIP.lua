--[[
	Copyright (c) 2012 Carreras Nicolas
	
	Permission is hereby granted, free of charge, to any person obtaining a copy
	of this software and associated documentation files (the "Software"), to deal
	in the Software without restriction, including without limitation the rights
	to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
	copies of the Software, and to permit persons to whom the Software is
	furnished to do so, subject to the following conditions:
	
	The above copyright notice and this permission notice shall be included in all
	copies or substantial portions of the Software.
	
	THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
	IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
	FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
	AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
	LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
	OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
	SOFTWARE.
--]]
--- Lua INI Parser.
-- It has never been that simple to use INI files with Lua.
--@author Dynodzzo

--hi guys its me gern05 and i modified it for cathead engine
--modified the load function so it loads a bit differently into an array, supporting for dots in names and empty [] groups ^_^
--the credit is still to the og author ofc

local LIP = {};

--- Returns a table containing all the data from the INI file.
--@param fileName The name of the INI file to parse. [string]
--@return The table containing all data from the INI file. [table]
function LIP.load(fileName)
	assert(type(fileName) == 'string', 'Parameter "fileName" must be a string.');
	local file
	if external then
		file = assert(io.open(fileName, 'r'), 'Error loading file : ' .. fileName);
	else
		file = assert(love.filesystem.newFile(fileName, "r"), 'Error loading file : ' .. fileName);
	end
	local data = {};
	local section = "";
	for line in file:lines() do
	--	local tempSection = line:match('^%[([^%[%]]+)%]$') or line == "[]";
		line = string.gsub(line, "%s+$", "")
		while string.sub(line, 1, 1) == "\t"
		or string.sub(line, 1, 1) == " " do
			line = string.sub(line, 2, #line)
		end
		local tempSection = (string.sub(line, 1, 1) == "[" and string.sub(line, #line, #line) == "]");
		if tempSection then
			section = string.sub(line, 2, string.len(line) - 1)
			if string.len(line) <= 2 then section = "" end
			data[section] = {};
		end
		if string.find(line, "=") and string.find(line, "=") > 1 then
			local param, value = string.sub(line, 1, string.find(line, "=") - 1), string.sub(line, string.find(line, "=") + 1, string.len(line));
			-- if(tonumber(value))then
			-- 	value = tonumber(value);
			-- elseif(value == 'true')then
			-- 	value = true;
			-- elseif(value == 'false')then
			-- 	value = false;
			-- end

			--those are strings by default, it would only convert by the functions in main.lua

			data[section][param] = value;
			-- if data[section] == nil then
			-- 	Print(section)
			-- 	Print(param)
			-- 	Print(value)
			-- end
		end
	end
	file:close();
	return data;
end

function pairsSortedByKey(t)
	local keys = {}
	for k in pairs(t) do
		table.insert(keys, k)
	end

	table.sort(keys, function(a, b)
		if #a == #b then
			return a < b
		else
			return #a < #b
		end
	end)

	local i = 0
	return function()
		i = i + 1
		if keys[i] then
			return keys[i], t[keys[i]]
		end
	end
end

--- Saves all the data from a table to an INI file.
--@param fileName The name of the INI file to fill. [string]
--@param data The table containing all the data to store. [table]
function LIP.save(fileName, data_o)
	assert(type(fileName) == 'string', 'Parameter "fileName" must be a string.');
	assert(type(data_o) == 'table', 'Parameter "data" must be a table.');
	local file
	if external then
		file = assert(io.open(fileName, 'w'), 'Error loading file : ' .. fileName);
	else
		local r, msg = love.filesystem.write(fileName, "")
		assert(r, 'Error creating file : ' .. fileName .. "      " .. tostring(msg))
		file = assert(love.filesystem.newFile(fileName, "w"), 'Error loading file : ' .. fileName);
	end
	local contents = '';
	local data = data_o
	for section, param in pairsSortedByKey(data) do
		if type(param) == "table" then

			contents = contents .. ('[%s]\n\n'):format(section);
			for key, value in pairsSortedByKey(param) do
				contents = contents .. "\t" .. ('%s=%s\n\n'):format(key, tostring(value));
			end
		end
	end
	file:write(contents);
	file:close();
end

return LIP;