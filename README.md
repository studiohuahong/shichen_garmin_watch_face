# 时辰 · Shichen

![Shichen wordmark in Sino-Torch](exports/shichen-hero.png)

A Garmin Connect IQ watch face that tells time using the traditional Chinese **时辰** (*shíchén*) system.

Traditional Chinese timekeeping divides the day into twelve two-hour periods, each named after one of the Earthly Branches (地支). For example, 子时 runs from 23:00 to 01:00, crossing midnight. [Hong Kong Observatory](https://www.hko.gov.hk/en/gts/time/stemsandbranches.htm)

The centered Sino-Torch lettering shows the branch and its first (初) or second (正) hour on the top line and the 15-minute interval within that hour on the bottom line. At 23:15, the two lines read **子初** and **壹刻**.

## Watch face previews

| Date and time hidden | 简体 · 24-Hour | 繁体 · 12-Hour | Number · 24-Hour | Number · 12-Hour |
| --- | --- | --- | --- | --- |
| <img src="exports/shichen-thumbnail-circle-2315.png" width="150" alt="Shichen at 23:15 showing only 子初 and 壹刻"> | <img src="exports/shichen-thumbnail-circle-1345.png" width="150" alt="Shichen showing 八月七日 and 十三点四十五时"> | <img src="exports/shichen-thumbnail-circle-1018.png" width="150" alt="Shichen showing 十月二十三日 and 上午十點十八分"> | <img src="exports/shichen-thumbnail-circle-0615.png" width="150" alt="Shichen showing 03/16 and 06:15"> | <img src="exports/shichen-thumbnail-circle-1930.png" width="150" alt="Shichen showing 12/09 and 7:30PM"> |

## Settings

- **Show Date and Time** is on by default. It displays the local month and day above the large lettering and the local clock time below it. Turn it off to show only the two large lines.
- **Date and Time Language** defaults to **简体**. Choose **简体**, **繁体**, or **Number** for the small date and clock lines.
- **Time Format** defaults to **24-Hour**. Each language option also supports **12-Hour**.
- **Main Letter Color** sets the color of the two large lines. **Date and Time Color** sets the color of the date and clock lines. Both default to `#f5f2e8` and accept six-digit hex codes with or without `#`.

| Date and Time Language | December 15 | 24-Hour at 8:30 a.m. | 12-Hour at 8:30 a.m. |
| --- | --- | --- | --- |
| 简体 | 十二月十五日 | 八点三十时 | 上午八点三十分 |
| 繁体 | 十二月十五日 | 八點三十時 | 上午八點三十分 |
| Number | `12/15` | `08:30` | `8:30AM` |

In the Chinese 12-hour formats, the time starts with 凌晨 for 00:00–05:59, 上午 for 06:00–11:59, 下午 for 12:00–17:59, and 晚上 for 18:00–23:59.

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

The two large lines and the wordmark use **中华薪火体** (*Sino-Torch*).

The small date and clock lines in **简体** and **繁体** use **Noto Sans CJK SC Regular**. [Source font](https://github.com/notofonts/noto-cjk/blob/main/Sans/OTF/SimplifiedChinese/NotoSansCJKsc-Regular.otf) · [Font license](resources/fonts/NotoSansCJK-LICENSE.txt)

The **Number** setting uses the watch’s built-in extra-tiny font. The numeric previews use the Forerunner 265 font.

To regenerate the watch face’s bitmap fonts, install Pillow and run these commands with local copies of the source fonts. Each command generates its font for 240, 360, and 416 px by default.

```sh
python3 tools/generate_time_fonts.py --font "/path/to/中华薪火体.ttf"
python3 tools/generate_time_fonts.py --date-time-font "/path/to/NotoSansCJKsc-Regular.otf"
```
