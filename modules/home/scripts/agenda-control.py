import getpass
import hashlib
import json
import os
import re
import sys
import urllib.error
import urllib.request
from datetime import datetime, time, timedelta
from pathlib import Path

import icalendar
import recurring_ical_events

CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "agenda" / "calendars"
CACHE = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "agenda"
MEETING = re.compile(
    r"https://(?:meet\.google\.com|teams\.microsoft\.com|teams\.live\.com|(?:[\w-]+\.)*zoom\.us)/[^\s<>\"'\\]+"
)
MAX_BYTES = 30 * 1024 * 1024


def write_private(path, data):
    path.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
    temporary = path.with_name(path.name + ".tmp")
    temporary.unlink(missing_ok=True)
    descriptor = os.open(temporary, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(descriptor, "wb") as target:
        target.write(data)
    os.replace(temporary, path)


def addresses():
    if not CONFIG.exists():
        return []
    lines = (line.strip() for line in CONFIG.read_text().splitlines())
    return [line for line in lines if line.startswith("https://")]


def download(address):
    request = urllib.request.Request(address, headers={"User-Agent": "agenda"})
    with urllib.request.urlopen(request, timeout=20) as response:
        if not response.url.startswith("https://"):
            raise ValueError("insecure redirect")
        data = response.read(MAX_BYTES + 1)
    if len(data) > MAX_BYTES or b"BEGIN:VCALENDAR" not in data[:1024]:
        raise ValueError("not a calendar")
    return data


def moment(value):
    if isinstance(value, datetime):
        return value.astimezone()
    return datetime.combine(value, time()).astimezone()


def declined(event, owner):
    attendees = event.get("ATTENDEE", [])
    if not isinstance(attendees, list):
        attendees = [attendees]
    for attendee in attendees:
        if str(attendee).lower() == "mailto:" + owner:
            return str(attendee.params.get("PARTSTAT", "")).upper() == "DECLINED"
    return False


def events_from(data, begin, end):
    calendar = icalendar.Calendar.from_ical(data)
    owner = str(calendar.get("X-WR-CALNAME", "")).lower()
    result = []
    for event in recurring_ical_events.of(calendar, skip_bad_series=True).between(begin, end):
        if str(event.get("STATUS", "")).upper() == "CANCELLED" or declined(event, owner):
            continue
        start = moment(event.start)
        place = str(event.get("LOCATION", "")).strip()
        source = " ".join(str(event.get(key, "")) for key in ("X-GOOGLE-CONFERENCE", "LOCATION", "DESCRIPTION"))
        meeting = MEETING.search(source)
        result.append(
            {
                "id": f"{event.get('UID', '')}@{int(start.timestamp())}",
                "start": int(start.timestamp() * 1000),
                "end": int(moment(event.end).timestamp() * 1000),
                "allDay": not isinstance(event.start, datetime),
                "title": str(event.get("SUMMARY", "")).strip() or "(Sin título)",
                "place": "" if place.startswith("https://") else place,
                "meeting": meeting.group(0) if meeting else "",
            }
        )
    return result


def fetch():
    today = datetime.combine(datetime.now().date(), time())
    begin = today - timedelta(days=today.weekday())
    found = {}
    error = ""
    configured = addresses()
    for address in configured:
        cached = CACHE / (hashlib.sha256(address.encode()).hexdigest()[:16] + ".ics")
        try:
            data = download(address)
            write_private(cached, data)
        except urllib.error.HTTPError as problem:
            error = "link" if problem.code in (401, 403, 404, 410) else "network"
            data = cached.read_bytes() if cached.exists() else None
        except (OSError, ValueError):
            error = "network"
            data = cached.read_bytes() if cached.exists() else None
        if data is None:
            continue
        try:
            for event in events_from(data, begin.astimezone(), (begin + timedelta(days=14)).astimezone()):
                found[event["id"]] = event
        except Exception:
            error = "format"
    events = sorted(found.values(), key=lambda event: (event["start"], event["end"]))
    print(json.dumps({"configured": bool(configured), "error": error, "events": events}, ensure_ascii=False))


def add():
    print("Conectar un calendario (solo lectura)\n")
    print("1. Abre https://calendar.google.com/calendar/r/settings en un computador.")
    print("2. En la columna izquierda, elige tu calendario > «Integrar el calendario».")
    print("3. Copia la «Dirección secreta en formato iCal».\n")
    print("Quien tenga esa dirección puede leer tu calendario: no la compartas.\n")
    address = getpass.getpass("Pégala aquí (no se verá) y pulsa Enter: ").strip()
    if address.startswith("webcal://"):
        address = "https://" + address[len("webcal://"):]
    if not address.startswith("https://"):
        return "La dirección debe empezar por https://"
    if address in addresses():
        return "Ese calendario ya estaba conectado."
    try:
        download(address)
    except urllib.error.HTTPError as problem:
        return f"El servidor respondió {problem.code}. Revisa que sea la dirección secreta."
    except (OSError, ValueError):
        return "No pude leer un calendario en esa dirección."
    previous = CONFIG.read_text().rstrip("\n") + "\n" if CONFIG.exists() else ""
    write_private(CONFIG, (previous.lstrip("\n") + address + "\n").encode())
    print("\nCalendario conectado.")
    return ""


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    if action == "fetch":
        fetch()
    elif action == "add":
        try:
            message = add()
        except (KeyboardInterrupt, EOFError):
            message = "Cancelado."
        if message:
            print("\n" + message)
        if sys.stdin.isatty():
            input("\nEnter para cerrar.")
        return 1 if message else 0
    else:
        print("Uso: agenda-control fetch | add", file=sys.stderr)
        return 2
    return 0


sys.exit(main())
