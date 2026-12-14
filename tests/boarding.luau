--!strict
local M = require("../src/shared/Match")
assert(M.allowed("Solo", 4, nil) and not M.allowed("Solo", 1, 1))
assert(M.allowed("Join", 3, nil) and not M.allowed("Join", 4, nil))
assert(not M.allowed("Join", 1, 1) and M.allowed("Leave", 2, 2))
assert(not M.allowed("Start", 1, 1) and not M.allowed("Start", 4, 2))
assert(M.allowed("Start", 2, 1) and M.allowed("Start", 4, 1))
assert(not M.allowed("Start", 5, 1) and not M.allowed("Other", 2, 1))
print("Salidas individuales, grupo, permisos y aforo verificados")
