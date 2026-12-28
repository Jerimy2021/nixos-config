{ pkgs }:

pkgs.writers.writePython3Bin "agenda-control" {
  libraries = with pkgs.python3Packages; [
    icalendar
    recurring-ical-events
  ];
  flakeIgnore = [ "E501" ];
} (builtins.readFile ./agenda-control.py)
