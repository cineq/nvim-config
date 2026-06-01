---@meta
---@diagnostic disable: unused-local

---@class LuassertAre
---@field equal fun(expected:any, actual:any, message?:string)
---@field same fun(expected:any, actual:any, message?:string)
---@field not_equal fun(expected:any, actual:any, message?:string)
---@field [string] fun(...):any

---@class Luassert
---@field is_true fun(value:any, message?:string)
---@field is_false fun(value:any, message?:string)
---@field is_nil fun(value:any, message?:string)
---@field is_not_nil fun(value:any, message?:string)
---@field equal fun(expected:any, actual:any, message?:string)
---@field equals fun(expected:any, actual:any, message?:string)
---@field same fun(expected:any, actual:any, message?:string)
---@field not_equal fun(expected:any, actual:any, message?:string)
---@field are LuassertAre
---@field [string] fun(...):any

-- Ustalamy typ globalnego assert (Luassert)
---@diagnostic disable: missing-fields
---@type Luassert
assert = assert

---@alias BustedBlock fun()

---@param name string
---@param fn BustedBlock
function describe(name, fn) end

---@param name string
---@param fn BustedBlock
function it(name, fn) end

---@param fn BustedBlock
function before_each(fn) end

---@param fn BustedBlock
function after_each(fn) end
