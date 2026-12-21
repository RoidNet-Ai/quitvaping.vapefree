"""quitvaping's sheet config for the App Store search placement.

The app's own theme colours (lib/core/theme/app_theme.dart), its own listing
titles and short descriptions per language, and its own captures. Copy is the
listing's own words: the title as the name, the clause after the colon as the
promise.
"""
CONFIG = {
 'template': {'layout': 'measured'},
 'captures': '{root}/test/goldens/{capture}.png',
 'lead': {'en': 1.16, 'ar': 1.34},
 'search_locales': (('ar', 'ar-SA'), ('de', 'de-DE'), ('en', 'en-US'),
                    ('es', 'es-ES'), ('fr', 'fr-FR'), ('tr', 'tr-TR')),
 'fonts': {},
 'palette_roles': {},
 'palette_extra': {'cream': (230, 246, 251),      # sky
                   'cream_deep': (201, 238, 245), # skyBottom
                   'terra': (23, 162, 184),       # aqua
                   'terra_dark': (11, 60, 73),    # ocean
                   'ink': (11, 60, 73),           # ocean
                   'sub_ink': (85, 97, 95),       # outline (light)
                   'sage': (127, 211, 227),       # skyTop
                   'sage_deep': (11, 60, 73),     # ocean
                   'sage_pale': (201, 238, 245),  # skyBottom
                   'peach': (255, 122, 89),       # coralFill
                   'butter': (255, 233, 184),     # warm accent, app's own
                   'frame': (6, 38, 48)},         # oceanDeep
 'brand': {},
 'search': {},
 # the search placement draws no icon; the composer still asks for the mark
 'icon': {'glyph': lambda *a, **k: None, 'span': 0.66, 'lift': 0.02},
}

_LAT = {'title': 'poppins/Poppins-Bold.ttf', 'pill': 'poppins/Poppins-Bold.ttf',
        'sub': 'noto/NotoSans-Bold.ttf', 'body': 'noto/NotoSans-Regular.ttf'}
_AR = {'title': 'almarai/Almarai-ExtraBold.ttf',
       'pill': 'almarai/Almarai-ExtraBold.ttf',
       'sub': 'almarai/Almarai-Bold.ttf', 'body': 'almarai/Almarai-Regular.ttf'}

# name and promise per language: the listing's title, and its short
# description after the colon. Nothing invented, nothing added.
_COPY = {
 'ar': ('ترك السجائر الإلكترونية والفيب', 'عدّاد أيام وتوفير المال وطوارئ للرغبة'),
 'de': ('Rauchstopp: Dampfen aufhören', 'Timer, Sparzähler und Craving SOS'),
 'en': ('Quit Vaping: Vape Free Tracker', 'Timer, savings and craving SOS'),
 'es': ('Dejar de Vapear: Contador', 'Contador, ahorro y SOS ansias'),
 'fr': ('Arrêter la Vape: Compteur', 'Compteur, économies et SOS envie'),
 'tr': ('Vape Bırakma: Sayaç ve Birikim', 'Sayaç, tasarruf ve kriz SOS'),
}
for _l, (_name, _promise) in _COPY.items():
    CONFIG['fonts'].update({(_l, r): f for r, f in (_AR if _l == 'ar' else _LAT).items()})
    CONFIG['brand'][_l] = (_name, _promise, [])
    CONFIG['search'][_l] = ''
