#!/usr/bin/env python3
"""Bundle the LineSkins Rojo tree + mock + a main script into one Luau file.

Usage: bundle.py <src_root_dir> <main.luau> <out.luau>
The src root dir is the folder that becomes the `LineSkins` ModuleScript
(init.luau) with child modules/folders.
"""
import os, sys

root, main, out = sys.argv[1], sys.argv[2], sys.argv[3]
here = os.path.dirname(os.path.abspath(__file__))
mock = open(os.path.join(here, "mock.luau"), encoding="utf-8").read()

nodes = []  # (id, name, parent_id, path or None)

def walk(path, name, parent):
    nid = len(nodes)
    if os.path.isdir(path):
        init = os.path.join(path, "init.luau")
        nodes.append((nid, name, parent, init if os.path.exists(init) else None))
        for ch in sorted(os.listdir(path)):
            if ch == "init.luau":
                continue
            full = os.path.join(path, ch)
            if os.path.isdir(full):
                walk(full, ch, nid)
            elif ch.endswith(".luau"):
                walk(full, ch[:-5], nid)
    else:
        nodes.append((nid, name, parent, path))
    return nid

walk(root, os.path.basename(root.rstrip("/")), -1)

parts = []
parts.append("local __MOCK = (function()\n" + mock + "\nend)()\n")
parts.append("""
local typeof = __MOCK.typeof
local Vector3, Vector2, CFrame, Color3 = __MOCK.Vector3, __MOCK.Vector2, __MOCK.CFrame, __MOCK.Color3
local NumberSequence, NumberSequenceKeypoint = __MOCK.NumberSequence, __MOCK.NumberSequenceKeypoint
local ColorSequence, ColorSequenceKeypoint = __MOCK.ColorSequence, __MOCK.ColorSequenceKeypoint
local NumberRange, Enum, Instance, workspace, Random = __MOCK.NumberRange, __MOCK.Enum, __MOCK.Instance, __MOCK.workspace, __MOCK.Random
local WARNINGS = {}
local function warn(...)
	local t = table.pack(...)
	for i = 1, t.n do t[i] = tostring(t[i]) end
	table.insert(WARNINGS, table.concat(t, " "))
	print("WARN", table.concat(t, " "))
end
local __NODES = {}
local __FNS = {}
local __CACHE = {}
local __NODE_MT = {}
__NODE_MT.__index = function(self, k)
	if k == "FindFirstChild" then
		return function(_, n) return rawget(self, "_children")[n] end
	elseif k == "GetChildren" then
		return function(_)
			local out = {}
			for _, c in pairs(rawget(self, "_children")) do table.insert(out, c) end
			table.sort(out, function(a, b) return a.Name < b.Name end)
			return out
		end
	elseif k == "IsA" then
		return function(_, cn) return cn == "ModuleScript" and rawget(self, "_fn") ~= nil or cn == "Folder" end
	end
	local c = rawget(self, "_children")[k]
	if c == nil then error("script node '" .. rawget(self, "Name") .. "' has no child '" .. tostring(k) .. "'", 2) end
	return c
end
local function require(node)
	local c = __CACHE[node]
	if c ~= nil then return c end
	local fn = rawget(node, "_fn")
	if not fn then error("require: not a ModuleScript: " .. tostring(rawget(node, "Name")), 2) end
	local v = fn(node)
	__CACHE[node] = v
	return v
end
""")
for nid, name, parent, path in nodes:
    parts.append(f'__NODES[{nid}] = setmetatable({{ Name = "{name}", _children = {{}} }}, __NODE_MT)\n')
    if parent >= 0:
        parts.append(f'rawset(__NODES[{nid}], "Parent", __NODES[{parent}]); rawget(__NODES[{parent}], "_children")["{name}"] = __NODES[{nid}]\n')
for nid, name, parent, path in nodes:
    if path:
        src = open(path, encoding="utf-8").read()
        parts.append(f"-- ==== {os.path.relpath(path, root)}\n")
        parts.append(f'rawset(__NODES[{nid}], "_fn", function(script)\n{src}\nend)\n')
parts.append("local ROOT = __NODES[0]\n")
parts.append("-- ==== MAIN\n" + open(main, encoding="utf-8").read())
open(out, "w", encoding="utf-8").write("".join(parts))
print("bundled", len(nodes), "nodes ->", out)
