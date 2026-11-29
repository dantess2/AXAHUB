return {
    Manifest = {
        ManifestVersion = 2,
        ApiVersion = 8,
        Id = "chaos-jenga",
        Name = {en = "Chaos Jenga", ru = "Ð¥Ð°Ð¾Ñ Ð”Ð¶ÐµÐ½Ð³Ð°"},
        Description = {
            en = "Teleports, Fly, Chaos and AutoWin",
            ru = "Ð¢ÐµÐ»ÐµÐ¿Ð¾Ñ€Ñ‚Ñ‹, ÐŸÐ¾Ð»Ñ‘Ñ‚, Ð¥Ð°Ð¾Ñ Ð¸ ÐÐ²Ñ‚Ð¾Ð¿Ð¾Ð±ÐµÐ´Ð°"
        },
        Tab = {
            Id = "chaos-jenga",
            Title = {en = "Chaos Jenga", ru = "Ð¥Ð°Ð¾Ñ Ð”Ð¶ÐµÐ½Ð³Ð°"},
            Description = {
                en = "Teleports, Fly, Chaos and AutoWin",
                ru = "Ð¢ÐµÐ»ÐµÐ¿Ð¾Ñ€Ñ‚Ñ‹, ÐŸÐ¾Ð»Ñ‘Ñ‚, Ð¥Ð°Ð¾Ñ Ð¸ ÐÐ²Ñ‚Ð¾Ð¿Ð¾Ð±ÐµÐ´Ð°"
            },
            Glyph = "J"
        },
        Items = {
            {
                Type = "Section",
                Id = "teleports_section",
                Order = 1,
                Text = {en = "QUICK TELEPORTS", ru = "Ð‘Ð«Ð¡Ð¢Ð Ð«Ð• Ð¢Ð•Ð›Ð•ÐŸÐžÐ Ð¢Ð«"}
            },
            {
                Type = "Button",
                Id = "teleport_victory",
                Order = 2,
                RowIndex = 1,
                Text = {en = "VICTORY", ru = "ÐŸÐžÐ‘Ð•Ð”Ð"},
                Action = "teleport",
                Args = {Destination = "Victory"},
                Row = {Id = "teleports", Count = 3, Height = 44, Gap = 6, Order = 2},
                Style = {
                    Color = {49, 54, 80}, TextSize = 13, TextWrapped = true,
                    AutoButtonColor = true, CornerRadius = 8,
                    LegacyFont = true, DisableTextTruncate = true,
                    StrokeColor = {91, 101, 135}, StrokeTransparency = 0.45
                }
            },
            {
                Type = "Button",
                Id = "teleport_parkour",
                Order = 2,
                RowIndex = 2,
                Text = {en = "PARKOUR", ru = "ÐŸÐÐ ÐšÐ£Ð "},
                Action = "teleport",
                Args = {Destination = "Parkour"},
                Row = {Id = "teleports", Count = 3, Height = 44, Gap = 6, Order = 2},
                Style = {
                    Color = {49, 54, 80}, TextSize = 13, TextWrapped = true,
                    AutoButtonColor = true, CornerRadius = 8,
                    LegacyFont = true, DisableTextTruncate = true,
                    StrokeColor = {91, 101, 135}, StrokeTransparency = 0.45
                }
            },
            {
                Type = "Button",
                Id = "teleport_attacker",
                Order = 2,
                RowIndex = 3,
                Text = {en = "ATTACKER", ru = "ÐÐ¢ÐÐšÐ£Ð®Ð©Ð˜Ð™"},
                Action = "teleport",
                Args = {Destination = "Attacker"},
                Row = {Id = "teleports", Count = 3, Height = 44, Gap = 6, Order = 2},
                Style = {
                    Color = {49, 54, 80}, TextSize = 13, TextWrapped = true,
                    AutoButtonColor = true, CornerRadius = 8,
                    LegacyFont = true, DisableTextTruncate = true,
                    StrokeColor = {91, 101, 135}, StrokeTransparency = 0.45
                }
            },
            {
                Type = "Section",
                Id = "movement_section",
                Order = 3,
                Text = {en = "FLY / CHAOS", ru = "ÐŸÐžÐ›ÐÐ¢ / Ð¥ÐÐžÐ¡"}
            },
            {
                Type = "Button",
                Id = "fly_toggle",
                Order = 4,
                RowIndex = 1,
                Toggle = true,
                Default = false,
                Text = {en = "FLY", ru = "ÐŸÐžÐ›ÐÐ¢"},
                Action = "fly.toggle",
                Row = {Id = "movement", Count = 2, Height = 44, Gap = 6, Order = 4},
                Style = {
                    Color = {39, 45, 64}, ActiveColor = {42, 112, 78},
                    TextSize = 13, TextWrapped = true, AutoButtonColor = true,
                    CornerRadius = 8, StrokeColor = {91, 101, 135}, StrokeTransparency = 0.45
                }
            },
            {
                Type = "Button",
                Id = "chaos_toggle",
                Order = 4,
                RowIndex = 2,
                Toggle = true,
                Default = false,
                Text = {en = "CHAOS", ru = "Ð¥ÐÐžÐ¡"},
                Action = "chaos.toggle",
                Row = {Id = "movement", Count = 2, Height = 44, Gap = 6, Order = 4},
                Style = {
                    Color = {39, 45, 64}, ActiveColor = {42, 112, 78},
                    TextSize = 13, TextWrapped = true, AutoButtonColor = true,
                    CornerRadius = 8, StrokeColor = {91, 101, 135}, StrokeTransparency = 0.45
                }
            },
            {
                Type = "Section",
                Id = "autowin_section",
                Order = 5,
                Text = {en = "AUTOWIN", ru = "ÐÐ’Ð¢ÐžÐŸÐžÐ‘Ð•Ð”Ð"}
            },
            {
                Type = "Button",
                Id = "autowin_toggle",
                Order = 6,
                RowIndex = 1,
                Toggle = true,
                Default = false,
                Text = {en = "AUTOWIN", ru = "ÐÐ’Ð¢ÐžÐŸÐžÐ‘Ð•Ð”Ð"},
                Action = "autowin.toggle",
                Row = {Id = "autowin", Count = 1, Height = 44, Gap = 6, Order = 6},
                Style = {
                    Color = {39, 45, 64}, ActiveColor = {42, 112, 78},
                    TextSize = 13, TextWrapped = true, AutoButtonColor = true,
                    CornerRadius = 8, StrokeColor = {91, 101, 135}, StrokeTransparency = 0.45
                }
            },
            {
                Type = "Label",
                Id = "cycles",
                Order = 7,
                Dynamic = true,
                Text = {en = "Cycles completed: 0", ru = "Ð’Ñ‹Ð¿Ð¾Ð»Ð½ÐµÐ½Ð¾ Ñ†Ð¸ÐºÐ»Ð¾Ð²: 0"}
            },
            {
                Type = "Label",
                Id = "status",
                Order = 8,
                Dynamic = true,
                Text = {en = "Status: OFF", ru = "Ð¡Ñ‚Ð°Ñ‚ÑƒÑ: Ð²Ñ‹ÐºÐ»ÑŽÑ‡ÐµÐ½"}
            },
            {
                Type = "Label",
                Id = "targets",
                Order = 9,
                Dynamic = true,
                Text = {
                    en = "Targets: Bus Â· Car Â· Noob Â· Dumpster",
                    ru = "Ð¦ÐµÐ»Ð¸: Bus Â· Car Â· Noob Â· Dumpster"
                }
            }
        }
    }
}
