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
    applied="Макрос / панель: принято / пропущено", noAssignment="Нет назначенных тотемов.",
    copy="Текст для чата", unavailable="Недоступно", choose="Выбрать", close="Закрыть",
    sent="Передано API / ошибки", received="Получено назначение от",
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
        applied="Macro / bar: accepted / skipped", noAssignment="No assigned totems.",
        copy="Chat text", unavailable="Unavailable", choose="Choose", close="Close",
        sent="Submitted to API / errors", received="Assignment received from", autoInspect="Auto-inspect in instances",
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

-- Original addon had German and French interfaces; keep those locales available.
local translations={
    deDE={
        title="Totem-Zuweisung",shaman="Schamane / Gruppe",talents="Talente",fire="Feuer",earth="Erde",
        water="Wasser",air="Luft",shield="Erdschild",send="Senden",options="Optionen",
        refresh="Aktualisieren",inspect="Talente prüfen",none="Keine",group="Gruppe / Schlachtzug",
        raid="Schlachtzug",whisper="Flüstern",alwaysWhisper="Auch flüstern",channel="Kanal",
        macro="Makro FantaRTT",apply="Selbst anwenden",page="Totemleiste",sets="Sets",new="Neu",
        rename="Umbenennen",update="Aktualisieren",load="Laden",delete="Löschen",noShamans="Keine Schamanen in der Gruppe",
        presetName="Name des Sets",mainTank="Haupttank",statusReady="Totems auswählen und Senden klicken",
        noData="Keine Daten",waiting="Warten",knownPeer="Kompatibles Addon erkannt",unknownPeer="Kein kompatibles Addon erkannt",
        blocked="Im Kampf oder bei eingeschränkten Daten nicht verfügbar.",noGroup="Du bist in keiner Gruppe.",
        applied="Makro / Leiste: angenommen / übersprungen",noAssignment="Keine Totems zugewiesen.",
        copy="Chattext",unavailable="Nicht verfügbar",choose="Auswählen",close="Schließen",
        sent="An API übergeben / Fehler",received="Zuweisung erhalten von",autoInspect="Auto-Prüfung in Instanzen",
        notKnown="Nicht in verfügbaren Totems gefunden",optionsHint="Optionen für Versand und eigenen Schamanen.",
        noChannel="Kein öffentlicher Kanal",needName="Namen eingeben.",exists="Set existiert bereits.",
        notFound="Vorhandenes Set auswählen.",confirmDelete="Erneut klicken zum Löschen",
        ownOnly="Nur eigener Schamane kann Zuweisungen anwenden.",noMacro="Makro konnte nicht erstellt/geändert werden.",
        noBar="Totemleiste nicht verfügbar.",inspectBusy="Prüfung belegt oder nicht verfügbar.",
        inspectTip="Klicken zum Prüfen. Maus darüber für Talente.",emptySlots="Leere Leistenplätze bleiben unverändert.",
        source="Quelle",custom="Kanal",noRoster="Gruppenliste derzeit nicht verfügbar.",receivedClear="Zuweisungen aktualisiert",
        noSpell="Zauber nicht verfügbar",esHint="Zielzuweisung; keine Prüfung des bekannten Zaubers.",
    },
    frFR={
        title="Attribution des totems",shaman="Chaman / groupe",talents="Talents",fire="Feu",earth="Terre",
        water="Eau",air="Air",shield="Bouclier de terre",send="Envoyer",options="Options",
        refresh="Actualiser",inspect="Inspecter les talents",none="Aucun",group="Groupe / raid",raid="Raid",
        whisper="Chuchotements",alwaysWhisper="Chuchoter aussi",channel="Canal",macro="Macro FantaRTT",
        apply="Appliquer à soi",page="Barre de totems",sets="Ensembles",new="Nouveau",rename="Renommer",
        update="Actualiser",load="Charger",delete="Supprimer",noShamans="Aucun chaman dans le groupe",
        presetName="Nom de l'ensemble",mainTank="Tank principal",statusReady="Choisir les totems puis Envoyer",
        noData="Pas de données",waiting="Attente",knownPeer="Addon compatible détecté",unknownPeer="Aucun addon compatible détecté",
        blocked="Indisponible en combat ou si les données sont restreintes.",noGroup="Vous n'êtes pas en groupe.",
        applied="Macro / barre : accepté / ignoré",noAssignment="Aucun totem attribué.",
        copy="Texte du chat",unavailable="Indisponible",choose="Choisir",close="Fermer",
        sent="Transmis à l'API / erreurs",received="Attribution reçue de",autoInspect="Inspection auto en instance",
        notKnown="Absent des totems disponibles",optionsHint="Options d'envoi et du chaman personnel.",
        noChannel="Aucun canal public",needName="Saisir un nom.",exists="Cet ensemble existe déjà.",
        notFound="Choisir un ensemble existant.",confirmDelete="Cliquer à nouveau pour supprimer",
        ownOnly="Seul votre chaman peut appliquer les attributions.",noMacro="Impossible de créer/modifier la macro.",
        noBar="Barre de totems indisponible.",inspectBusy="Inspection occupée ou indisponible.",
        inspectTip="Cliquer pour inspecter. Survoler pour voir les talents.",emptySlots="Les emplacements vides restent inchangés.",
        source="Source",custom="Canal",noRoster="Liste du groupe actuellement indisponible.",receivedClear="Attributions mises à jour",
        noSpell="Sort indisponible",esHint="Attribution de cible, sans vérifier le sort appris.",
    },
}
for k,v in pairs(translations[GetLocale()] or {}) do A.L[k]=v end
