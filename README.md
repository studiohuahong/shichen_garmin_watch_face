# 时辰 · Shichen

![shichen-hero](exports/shichen-hero.png)

A Garmin Connect IQ watch face that tells time using the traditional Chinese **时辰** (*shíchén*) system. 

Traditional Chinese timekeeping divides the day into twelve two-hour periods, each named after one of the Earthly Branches (地支). For example, 子时 runs from 23:00 to 01:00, crossing midnight. [Hong Kong Observatory](https://www.hko.gov.hk/en/gts/time/stemsandbranches.htm)

The two large lines show the branch and its first (初) or second (正) hour, followed by the 15-minute interval within that hour. At 23:15, they display **子初** above **壹刻**.

**Show Date and Time** is on by default in the watch face settings. It adds the local calendar date above the large text and the 24-hour clock time below it. You can toggle off in the app setting for a cleaner layout.

## Clock time lookup

| 时辰 | First hour (初) | Second hour (正) |
| --- | --- | --- |
| 子时 | 23:00–23:59 | 00:00–00:59 |
| 丑时 | 01:00–01:59 | 02:00–02:59 |
| 寅时 | 03:00–03:59 | 04:00–04:59 |
| 卯时 | 05:00–05:59 | 06:00–06:59 |
| 辰时 | 07:00–07:59 | 08:00–08:59 |
| 巳时 | 09:00–09:59 | 10:00–10:59 |
| 午时 | 11:00–11:59 | 12:00–12:59 |
| 未时 | 13:00–13:59 | 14:00–14:59 |
| 申时 | 15:00–15:59 | 16:00–16:59 |
| 酉时 | 17:00–17:59 | 18:00–18:59 |
| 戌时 | 19:00–19:59 | 20:00–20:59 |
| 亥时 | 21:00–21:59 | 22:00–22:59 |

| Minutes past the hour | Quarter |
| --- | --- |
| 00–14 | 初刻 |
| 15–29 | 壹刻 |
| 30–44 | 贰刻 |
| 45–59 | 叁刻 |

## Font credit

The watch face uses **汉仪新蒂苏孝慈碑** (*Hanyi Senty Suci Tablet*). This project is for personal, non-commercial use, and fully open sourced. The font is subject to Senty Font’s terms. [Official font page](https://www.sentyfont.com/suci.htm)

The small date and time lines use bitmap glyphs from **Noto Sans CJK SC Regular**. To regenerate them, run `python3 tools/generate_time_fonts.py --date-time-font path/to/NotoSansCJKsc-Regular.otf` with Pillow installed. [Source font](https://github.com/notofonts/noto-cjk/blob/main/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Regular.otf) · [Font license](resources/fonts/NotoSansCJK-LICENSE.txt)
