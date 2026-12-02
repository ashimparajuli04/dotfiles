.pragma library

// Parses the JSON array emitted by `gtasks list --json` and buckets tasks by
// due date for the clock pill's Tasks tab. Deliberately standalone: a
// .pragma library can't import CalUtil.js, so the few date helpers it needs
// are duplicated here.

var MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

function pad2(n) {
    return (n < 10 ? "0" : "") + n
}

function fmtDate(d) {
    return d.getFullYear() + "-" + pad2(d.getMonth() + 1) + "-" + pad2(d.getDate())
}

function parseDate(s) {
    var p = ("" + s).split("-")
    if (p.length !== 3)
        return new Date()
    return new Date(parseInt(p[0], 10), parseInt(p[1], 10) - 1, parseInt(p[2], 10))
}

function addDays(d, n) {
    return new Date(d.getFullYear(), d.getMonth(), d.getDate() + n)
}

// "2026-10-13" -> "OCT 13"
function shortDate(due) {
    if (!due)
        return ""
    var d = parseDate(due)
    return MONTHS[d.getMonth()] + " " + d.getDate()
}

function parseTasks(text) {
    var out = []
    if (!text)
        return out
    var arr
    try {
        arr = JSON.parse("" + text)
    } catch (e) {
        return out
    }
    if (!arr || arr.length === undefined)
        return out
    for (var i = 0; i < arr.length; i++) {
        var t = arr[i]
        if (!t || t.status === "completed" || !t.id)
            continue
        out.push({
            "id": "" + t.id,
            "listId": "" + (t.listId || ""),
            "list": t.list || "",
            "title": (t.title && ("" + t.title).length) ? ("" + t.title) : "(untitled)",
            "notes": t.notes || "",
            "due": t.due || "",
            "status": t.status || "needsAction"
        })
    }
    return out
}

function cmpTasks(a, b) {
    var da = a.due || "9999-99-99"
    var db = b.due || "9999-99-99"
    if (da !== db)
        return da < db ? -1 : 1
    if (a.title !== b.title)
        return a.title < b.title ? -1 : 1
    return 0
}

function bucketOf(due, todayStr, tomorrowStr) {
    if (due === "")
        return "NODATE"
    if (due < todayStr)
        return "OVERDUE"
    if (due === todayStr)
        return "TODAY"
    if (due === tomorrowStr)
        return "TOMORROW"
    return "UPCOMING"
}

// Returns [{ key, label, accent, items: [...] }] for the non-empty buckets,
// in OVERDUE -> TODAY -> TOMORROW -> UPCOMING -> NO DATE order.
function buildSections(tasks, todayStr) {
    var today = todayStr || fmtDate(new Date())
    var tomorrowStr = fmtDate(addDays(parseDate(today), 1))

    var order = ["OVERDUE", "TODAY", "TOMORROW", "UPCOMING", "NODATE"]
    var meta = {
        "OVERDUE": { "label": "OVERDUE", "accent": "#FF453A" },
        "TODAY": { "label": "TODAY", "accent": "#FF453A" },
        "TOMORROW": { "label": "TOMORROW", "accent": "#98989F" },
        "UPCOMING": { "label": "UPCOMING", "accent": "#98989F" },
        "NODATE": { "label": "NO DATE", "accent": "#98989F" }
    }

    var buckets = {}
    for (var i = 0; i < order.length; i++)
        buckets[order[i]] = []

    for (var j = 0; j < tasks.length; j++)
        buckets[bucketOf(tasks[j].due, today, tomorrowStr)].push(tasks[j])

    var out = []
    for (var k = 0; k < order.length; k++) {
        var key = order[k]
        if (buckets[key].length === 0)
            continue
        buckets[key].sort(cmpTasks)
        out.push({ "key": key, "label": meta[key].label, "accent": meta[key].accent, "items": buckets[key] })
    }
    return out
}
