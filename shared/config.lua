return {
    -- 'auto', 'esx', 'qbcore', 'qbox' or 'standalone'
    framework = 'auto',

    serverName = 'My Server',

    -- Players can rebind this in GTA settings. F6 is used by the ESX job menus.
    settingsKey = 'F4',

    -- Buttons on the right. With a command, the player's own key for it is shown and `key` is the fallback.
    -- Icons must exist in web/src/lib/icons.json.
    keys = {
        { name = 'Phone', key = 'F1', icon = 'cellphone', command = 'openPhone' },
        { name = 'Inventory', key = 'F2', icon = 'bag-personal', command = '+inv' },
        { name = 'Animations', key = 'F3', icon = 'chart-donut', command = 'animmenu' },
        { name = 'Settings', key = 'F4', icon = 'cog', command = '+hud_settings' },
    },

    -- HUD stat = name in esx_status, or in the player's metadata on QBCore and Qbox.
    -- A stat stays hidden until the framework reports it.
    statuses = {
        food = 'hunger',
        water = 'thirst',
        stress = 'stress',
    },

    -- HUD balance = the framework's account. A balance stays hidden when the account does not exist.
    accounts = {
        esx = { cash = 'money', bank = 'bank', marked = 'black_money', coin = 'coin' },
        qbcore = { cash = 'cash', bank = 'bank', marked = 'black_money', coin = 'crypto' },
        qbox = { cash = 'cash', bank = 'bank', marked = 'black_money', coin = 'crypto' },
        -- Names used with exports.SY_Hud:SetMoney
        standalone = { cash = 'cash', bank = 'bank', marked = 'marked', coin = 'coin' },
    },

    -- ESX only: job grades that see the society balance. Keep the same as Config.BossGrades in esx_society.
    -- QBCore and Qbox mark their bosses themselves (isboss).
    bossGrades = {
        boss = true,
    },

    -- Seconds without input before "Hide when idle" hides the HUD
    idleAfter = 30,

    -- 1.0 is the designed size
    minimapScale = 1.0,

    -- Moves the HUD's frame if it does not sit exactly on the game's map.
    -- Pixels on a 1080p screen; size is a multiplier.
    frame = {
        square = { x = 0, y = 0, size = 1.0 },
        circular = { x = 0, y = 0, size = 1.0 },
    },

    -- Turn signals. Players can rebind these too.
    signalKeys = {
        left = 'LEFT',
        right = 'RIGHT',
        hazard = 'DOWN',
    },
}
