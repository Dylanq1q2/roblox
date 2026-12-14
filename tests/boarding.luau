--!strict
local M = require("../src/shared/Match")
local options = {dock=3,capacity=2,difficulty=1,mode=2,code="123456"}
assert(M.valid(options) and not M.valid({}))
options.code="abcd"
assert(not M.valid(options))
options.code=""
options.dock=0/0
assert(not M.valid(options))
assert(M.canRescue(10,false,true,true))
assert(not M.canRescue(11,false,true,true) and not M.canRescue(1,true,true,true))
assert(not M.canRescue(1,false,true,false) and not M.canRescue(1,false,false,true))
assert(M.allowed("Solo", 4, nil) and not M.allowed("Solo", 1, 1))
assert(M.allowed("Join", 3, nil) and not M.allowed("Join", 4, nil))
assert(not M.allowed("Join", 1, 1) and M.allowed("Leave", 2, 2))
assert(not M.allowed("Start", 1, 1) and not M.allowed("Start", 4, 2))
assert(M.allowed("Start", 2, 1) and M.allowed("Start", 4, 1))
assert(not M.allowed("Start", 5, 1) and not M.allowed("Other", 2, 1))
print("Salidas individuales, grupo, permisos y aforo verificados")
