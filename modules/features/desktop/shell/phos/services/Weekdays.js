.pragma library
.import QtQuick as Quick

function order(locale) {
    return [0, 1, 2, 3, 4, 5, 6].map(offset => (locale.firstDayOfWeek + offset) % 7);
}

function shortName(locale, day) {
    return locale.standaloneDayName(day % 7, Quick.Locale.ShortFormat).replace(/\.$/, "");
}
