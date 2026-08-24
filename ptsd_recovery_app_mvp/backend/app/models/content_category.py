from enum import Enum


class ContentCategory(str, Enum):
    BREATHING = "breathing"
    JOURNALING = "journaling"
    GRATITUDE = "gratitude"
    RIDDLE = "riddle"
    MOVIE = "movie"
    SONG = "song"
    CUSTOM = "custom"