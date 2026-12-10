local _, A = ...
local ru = GetLocale() == "ruRU"
A.L = setmetatable(ru and {
    title="Распределение тотемов", shaman="Шаман / группа", fire="Огонь", earth="Земля",
    water="Вода", air="Воздух", send="Отправить", options="Настройки",
    refresh="Обновить", none="Нет", group="Группа", raid="Рейд",
    whisper="Личные сообщения", alwaysWhisper="Дублировать в ЛС", channel="Канал",
    macro="Макрос FantaRTT", apply="Применить себе", page="Панель тотемов", sets="Наборы",
    new="Новый", rename="Переименовать", update="Обновить", load="Загрузить", delete="Удалить",
    noShamans="В группе нет шаманов", presetName="Название набора", statusReady="Выбери тотемы и нажми «Отправить»", noData="Нет данных", waiting="Ожидание",
    knownPeer="Аддон совместим", unknownPeer="Совместимый аддон не обнаружен",
    blocked="Недоступно в бою или при ограничении данных.", noGroup="Ты не в группе.",
    applied="Макрос / панель: принято / пропущено", noAssignment="Нет назначенных тотемов.",
    copy="Текст для чата", unavailable="Недоступно", choose="Выбрать", close="Закрыть",
    sent="Передано API / ошибки", received="Получено назначение от",
    notKnown="Не найден в списке доступных тотемов",
    optionsHint="Настройки применяются к отправке и к собственному шаману.",
    noChannel="Без общего канала", needName="Введите название.", exists="Такой набор уже существует.",
    notFound="Выберите существующий набор.", confirmDelete="Нажми ещё раз для удаления",
    ownOnly="Применить можно только к своему шаману.", noMacro="Не удалось создать или изменить макрос.",
    noBar="Панель тотемов недоступна.", emptySlots="Пустые ячейки панели не меняются.", source="Источник", custom="Канал",
    noRoster="Состав группы сейчас недоступен.", receivedClear="Назначения обновлены",
    noSpell="Заклинание недоступно", } or {}, {__index=function(_, key)
    local en = {
        title="Raid totem assignments", shaman="Shaman / group", fire="Fire", earth="Earth",
        water="Water", air="Air", send="Send", options="Options", refresh="Refresh",
        none="None", group="Party", raid="Raid", whisper="Whispers",
        alwaysWhisper="Also whisper", channel="Channel", macro="FantaRTT macro", apply="Apply to self",
        page="Totem bar", sets="Presets", new="New", rename="Rename", update="Update", load="Load", delete="Delete",
        noShamans="No shamans in the group", presetName="Preset name", statusReady="Choose totems, then click Send", noData="No data", waiting="Waiting",
        knownPeer="Compatible addon detected", unknownPeer="No compatible addon detected",
        blocked="Unavailable in combat or while data is restricted.", noGroup="You are not in a group.",
        applied="Macro / bar: accepted / skipped", noAssignment="No assigned totems.",
        copy="Chat text", unavailable="Unavailable", choose="Choose", close="Close",
        sent="Submitted to API / errors", received="Assignment received from", notKnown="Not found in available totems", optionsHint="Options affect sending and your own shaman.",
        noChannel="No public channel", needName="Enter a name.", exists="That preset already exists.",
        notFound="Select an existing preset.", confirmDelete="Click again to delete",
        ownOnly="Only your own shaman can apply assignments.", noMacro="Could not create or update macro.",
        noBar="Totem bar API unavailable.", emptySlots="Empty bar slots are left unchanged.", source="Source", custom="Channel",
        noRoster="Group roster currently unavailable.", receivedClear="Assignments updated",
        noSpell="Spell unavailable", }
    return en[key] or key
end})
-- Canonical rank-one identifiers. The receiving shaman resolves the local rank.
-- Forever 1.60.1.71346 spellbook catalogue, 21 totems. Fire Nova and Tranquil Air removed;
-- Decoy Totem is not confirmed as player-obtainable. Frost Resistance is Fire; Fire Resistance is Water.
-- Source: https://www.wowhead.com/forever/changes/spellbook/shaman/call-of-the-spirits
-- Native element/rank validation is available via /rtt totems.
A.elements = {
    { key="fire", icon="Interface\\Icons\\Spell_Fire_SelfDestruct", spells={3599,8227,8190,8181} },
    { key="earth", icon="Interface\\Icons\\Spell_Nature_StrengthOfEarthTotem02", spells={8071,2484,5730,8075,8143} },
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
        title="Totem-Zuweisung",shaman="Schamane / Gruppe",fire="Feuer",earth="Erde",
        water="Wasser",air="Luft",send="Senden",options="Optionen",
        refresh="Aktualisieren",none="Keine",group="Gruppe / Schlachtzug",
        raid="Schlachtzug",whisper="Flüstern",alwaysWhisper="Auch flüstern",channel="Kanal",
        macro="Makro FantaRTT",apply="Selbst anwenden",page="Totemleiste",sets="Sets",new="Neu",
        rename="Umbenennen",update="Aktualisieren",load="Laden",delete="Löschen",noShamans="Keine Schamanen in der Gruppe",
        presetName="Name des Sets",statusReady="Totems auswählen und Senden klicken",
        noData="Keine Daten",waiting="Warten",knownPeer="Kompatibles Addon erkannt",unknownPeer="Kein kompatibles Addon erkannt",
        blocked="Im Kampf oder bei eingeschränkten Daten nicht verfügbar.",noGroup="Du bist in keiner Gruppe.",
        applied="Makro / Leiste: angenommen / übersprungen",noAssignment="Keine Totems zugewiesen.",
        copy="Chattext",unavailable="Nicht verfügbar",choose="Auswählen",close="Schließen",
        sent="An API übergeben / Fehler",received="Zuweisung erhalten von",notKnown="Nicht in verfügbaren Totems gefunden",optionsHint="Optionen für Versand und eigenen Schamanen.",
        noChannel="Kein öffentlicher Kanal",needName="Namen eingeben.",exists="Set existiert bereits.",
        notFound="Vorhandenes Set auswählen.",confirmDelete="Erneut klicken zum Löschen",
        ownOnly="Nur eigener Schamane kann Zuweisungen anwenden.",noMacro="Makro konnte nicht erstellt/geändert werden.",
        noBar="Totemleiste nicht verfügbar.",emptySlots="Leere Leistenplätze bleiben unverändert.",
        source="Quelle",custom="Kanal",noRoster="Gruppenliste derzeit nicht verfügbar.",receivedClear="Zuweisungen aktualisiert",
        noSpell="Zauber nicht verfügbar",},
    frFR={
        title="Attribution des totems",shaman="Chaman / groupe",fire="Feu",earth="Terre",
        water="Eau",air="Air",send="Envoyer",options="Options",
        refresh="Actualiser",none="Aucun",group="Groupe / raid",raid="Raid",
        whisper="Chuchotements",alwaysWhisper="Chuchoter aussi",channel="Canal",macro="Macro FantaRTT",
        apply="Appliquer à soi",page="Barre de totems",sets="Ensembles",new="Nouveau",rename="Renommer",
        update="Actualiser",load="Charger",delete="Supprimer",noShamans="Aucun chaman dans le groupe",
        presetName="Nom de l'ensemble",statusReady="Choisir les totems puis Envoyer",
        noData="Pas de données",waiting="Attente",knownPeer="Addon compatible détecté",unknownPeer="Aucun addon compatible détecté",
        blocked="Indisponible en combat ou si les données sont restreintes.",noGroup="Vous n'êtes pas en groupe.",
        applied="Macro / barre : accepté / ignoré",noAssignment="Aucun totem attribué.",
        copy="Texte du chat",unavailable="Indisponible",choose="Choisir",close="Fermer",
        sent="Transmis à l'API / erreurs",received="Attribution reçue de",notKnown="Absent des totems disponibles",optionsHint="Options d'envoi et du chaman personnel.",
        noChannel="Aucun canal public",needName="Saisir un nom.",exists="Cet ensemble existe déjà.",
        notFound="Choisir un ensemble existant.",confirmDelete="Cliquer à nouveau pour supprimer",
        ownOnly="Seul votre chaman peut appliquer les attributions.",noMacro="Impossible de créer/modifier la macro.",
        noBar="Barre de totems indisponible.",emptySlots="Les emplacements vides restent inchangés.",
        source="Source",custom="Canal",noRoster="Liste du groupe actuellement indisponible.",receivedClear="Attributions mises à jour",
        noSpell="Sort indisponible",},
}
for k,v in pairs(translations[GetLocale()] or {}) do A.L[k]=v end

local optionTips={
    enUS={
        channelTip="Choose where Send posts readable assignments. Addon messages still go to the group.",
        whisperTip="Also whisper assignments to shamans without a compatible addon when a public channel is selected. With no public channel, whisper is the fallback.",
        macroTip="Apply to self creates or updates your own FantaRTT castsequence macro. You still press the macro to cast each totem.",
        pageTip="Choose which of the three native Call sets Apply to self updates. None leaves the bar unchanged; empty assignments do not clear slots.",
        applyTip="Apply your assigned totems to the enabled macro and selected native bar set. Only works for your own shaman outside combat.",
        optionsTip="Show or hide sending and self-application options.",
        sendTip="Send current assignments to the group and configured chat recipients.",
        refreshTip="Refresh the group roster and announce addon compatibility.",
    },
    ruRU={
        channelTip="Куда отправлять текст назначений при нажатии «Отправить». Служебные сообщения аддона всё равно передаются группе.",
        whisperTip="Дублирует назначения в личные сообщения шаманам без совместимого аддона при выбранном общем канале. Без общего канала ЛС используются по умолчанию.",
        macroTip="При нажатии «Применить себе» создаёт или обновляет макрос FantaRTT. Для установки каждого тотема макрос нужно нажимать самостоятельно.",
        pageTip="Выбирает один из трёх наборов стандартной панели для кнопки «Применить себе». «Нет» не меняет панель. Пустые назначения не очищают ячейки.",
        applyTip="Применяет ваши назначения к включённому макросу и выбранному набору панели. Только для своего шамана вне боя.",
        optionsTip="Показать или скрыть настройки отправки и применения.",
        sendTip="Передаёт текущие назначения группе и выбранным получателям в чате.",
        refreshTip="Обновляет состав группы и объявляет совместимость аддона.",
    },
    deDE={
        channelTip="Chatkanal für lesbare Zuweisungen. Addon-Nachrichten gehen weiterhin an die Gruppe.",
        whisperTip="Zusätzlich an Schamanen ohne kompatibles Addon flüstern; ohne öffentlichen Kanal wird ohnehin geflüstert.",
        macroTip="Selbst anwenden erstellt oder aktualisiert das Makro FantaRTT. Jeder Totemzauber erfordert einen Tastendruck.",
        pageTip="Wählt das native Totemset. Keine lässt die Leiste unverändert; leere Zuweisungen löschen nichts.",
        applyTip="Wendet die eigenen Zuweisungen außerhalb des Kampfes auf Makro und gewähltes Set an.",
        optionsTip="Versand- und Anwendungsoptionen anzeigen oder ausblenden.",
        sendTip="Aktuelle Zuweisungen senden.",
        refreshTip="Gruppenliste und Addon-Kompatibilität aktualisieren.",
    },
    frFR={
        channelTip="Canal des attributions lisibles. Les messages addon restent envoyés au groupe.",
        whisperTip="Chuchoter aussi aux chamans sans addon compatible; sans canal public, le chuchotement reste le recours.",
        macroTip="Appliquer à soi crée ou actualise la macro FantaRTT. Chaque totem nécessite un appui.",
        pageTip="Choisit le set natif à modifier. Aucun ne modifie pas la barre; les cases vides restent inchangées.",
        applyTip="Applique vos attributions à la macro et au set choisi, hors combat.",
        optionsTip="Afficher ou masquer les options d'envoi et d'application.",
        sendTip="Envoyer les attributions actuelles.",
        refreshTip="Actualiser le groupe et la compatibilité addon.",
    },
}
for k,v in pairs(optionTips[GetLocale()] or optionTips.enUS) do A.L[k]=v end
