local _, A = ...
local ru = GetLocale() == "ruRU"
A.L = setmetatable(ru and {
    title="Распределение тотемов", shaman="Шаман / группа", talents="Таланты", fire="Огонь", earth="Земля",
    water="Вода", air="Воздух", shield="Щит земли", send="Отправить", options="Настройки",
    refresh="Обновить", inspect="Осмотр талантов", none="Нет", group="Группа", raid="Рейд",
    whisper="Личные сообщения", alwaysWhisper="Дублировать в ЛС", channel="Канал",
    macro="Макрос FantaRTT", apply="Применить себе", page="Панель тотемов", sets="Наборы",
    new="Новый", rename="Переименовать", update="Обновить", load="Загрузить", delete="Удалить",
    noShamans="В группе нет шаманов", presetName="Название набора", mainTank="Главный танк",
    statusReady="Выбери тотемы и нажми «Отправить»", noData="Нет данных", waiting="Ожидание",
    knownPeer="Аддон совместим", unknownPeer="Совместимый аддон не обнаружен",
    blocked="Недоступно в бою или при ограничении данных.", noGroup="Ты не в группе.",
    applied="Макрос / панель: успешно / пропущено", noAssignment="Нет назначенных тотемов.",
    copy="Текст для чата", unavailable="Недоступно", choose="Выбрать", close="Закрыть",
    sent="Отправлено / не удалось", received="Получено назначение от",
    autoInspect="Автоосмотр в подземельях", notKnown="Не найден в списке доступных тотемов",
    optionsHint="Настройки применяются к отправке и к собственному шаману.",
    noChannel="Без общего канала", needName="Введите название.", exists="Такой набор уже существует.",
    notFound="Выберите существующий набор.", confirmDelete="Нажми ещё раз для удаления",
    ownOnly="Применить можно только к своему шаману.", noMacro="Не удалось создать или изменить макрос.",
    noBar="Панель тотемов недоступна.", inspectBusy="Осмотр занят или недоступен.",
    inspectTip="Нажми, чтобы запросить таланты. Наведи для списка изученных талантов.",
    emptySlots="Пустые ячейки панели не меняются.", source="Источник", custom="Канал",
    noRoster="Состав группы сейчас недоступен.", receivedClear="Назначения обновлены",
    noSpell="Заклинание недоступно", esHint="Назначение цели, не проверка наличия заклинания.",
} or {}, {__index=function(_, key)
    local en = {
        title="Raid totem assignments", shaman="Shaman / group", talents="Talents", fire="Fire", earth="Earth",
        water="Water", air="Air", shield="Earth Shield", send="Send", options="Options", refresh="Refresh",
        inspect="Inspect talents", none="None", group="Party", raid="Raid", whisper="Whispers",
        alwaysWhisper="Also whisper", channel="Channel", macro="FantaRTT macro", apply="Apply to self",
        page="Totem bar", sets="Presets", new="New", rename="Rename", update="Update", load="Load", delete="Delete",
        noShamans="No shamans in the group", presetName="Preset name", mainTank="Main tank",
        statusReady="Choose totems, then click Send", noData="No data", waiting="Waiting",
        knownPeer="Compatible addon detected", unknownPeer="No compatible addon detected",
        blocked="Unavailable in combat or while data is restricted.", noGroup="You are not in a group.",
        applied="Macro / bar: succeeded / skipped", noAssignment="No assigned totems.",
        copy="Chat text", unavailable="Unavailable", choose="Choose", close="Close",
        sent="Sent / failed", received="Assignment received from", autoInspect="Auto-inspect in instances",
        notKnown="Not found in available totems", optionsHint="Options affect sending and your own shaman.",
        noChannel="No public channel", needName="Enter a name.", exists="That preset already exists.",
        notFound="Select an existing preset.", confirmDelete="Click again to delete",
        ownOnly="Only your own shaman can apply assignments.", noMacro="Could not create or update macro.",
        noBar="Totem bar API unavailable.", inspectBusy="Inspect is busy or unavailable.",
        inspectTip="Click to request talents. Hover for learned talents.",
        emptySlots="Empty bar slots are left unchanged.", source="Source", custom="Channel",
        noRoster="Group roster currently unavailable.", receivedClear="Assignments updated",
        noSpell="Spell unavailable", esHint="Target assignment only; does not assert spell availability.",
    }
    return en[key] or key
end})
-- Canonical rank-one identifiers. The receiving shaman resolves the local rank.
-- No Cataclysm-only spells are intentionally listed.
A.elements = {
    { key="fire", icon="Interface\\Icons\\Spell_Fire_SelfDestruct", spells={3599,8227,8190,8181} },
    { key="earth", icon="Interface\\Icons\\Spell_Nature_StrengthOfEarthTotem02", spells={8071,2484,5730,8075,8143,425874} },
    { key="water", icon="Interface\\Icons\\Spell_Frost_SummonWaterElemental", spells={5394,5675,8166,8170,8184,16190} },
    { key="air", icon="Interface\\Icons\\Spell_Nature_Windfury", spells={8512,8835,8177,10595,15107,6495} },
}
A.questionIcon = "Interface\\Icons\\INV_Misc_QuestionMark"
A.callSpells = {66842,66843,66844}
A.protocol = "FantaRT"
A.legacyProtocol = "RAIDTOTEMS"
