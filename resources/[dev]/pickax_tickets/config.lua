Config = {}

Config.Enabled = false
Config.StaffGroups = { mod = true, admin = true, superadmin = true }   -- groupes ESX pouvant gérer les tickets et les sanctions
Config.ReportCooldown = 60        -- secondes entre deux tickets d'un même joueur
Config.MaxOpenPerPlayer = 3       -- tickets ouverts simultanés par joueur
Config.MaxLength = 300            -- caractères d'un message
Config.WebhookUrl = ''            -- facultatif : webhook Discord prévenu à chaque nouveau ticket
