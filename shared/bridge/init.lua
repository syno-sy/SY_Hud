-- The one place that picks the framework's file, for the side it runs on
local framework = require 'shared.framework'
local name = framework == 'qbox' and 'qb' or framework == 'qbcore' and 'qb' or framework

return require(('shared.bridge.%s.%s'):format(lib.context, name))
