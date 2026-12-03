.pragma library
// The Dashboard shell's drawer: today's date, the time and the month's
// calendar. It is JavaScript (calendar.d.ts says its type) because
// ljos-web at the pin has no `Clock` yet, and a file of Ljós's API has
// no `Date`.
const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

function pad2(n) {
    return n < 10 ? "0" + n : "" + n;
}

function isoWeek(date) {
    const utc = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
    utc.setUTCDate(utc.getUTCDate() + 4 - (utc.getUTCDay() || 7));
    const yearStart = new Date(Date.UTC(utc.getUTCFullYear(), 0, 1));
    return Math.ceil(((utc - yearStart) / 86400000 + 1) / 7);
}

function now() {
    const d = new Date();
    const year = d.getFullYear();
    const month = d.getMonth();
    const day = d.getDate();
    const first = new Date(year, month, 1);
    const start = new Date(year, month, 1 - (first.getDay() + 6) % 7);
    const cells = [];
    for (let i = 0; i < 42; i++) {
        const cur = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i);
        cells.push({
            day: cur.getDate(),
            inMonth: cur.getMonth() === month,
            today: cur.getMonth() === month && cur.getDate() === day
        });
    }
    return {
        dd: pad2(day),
        mm: pad2(month + 1),
        weekday: days[d.getDay()],
        week: isoWeek(d),
        time: pad2(d.getHours()) + ":" + pad2(d.getMinutes()),
        monthYear: months[month] + " " + year,
        cells: cells
    };
}
