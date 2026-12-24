# The points

## The formulas

In the races the counter starts high and **goes down on every frame** until you cross the line. In the jumps and the throws, the metres are multiplied.

| Event | Points | For 1,000 |
|---|---|---|
| 100 metres | 3783, minus 271.2 per second | 10.25 s |
| 400 metres | 3339, minus 50.4 per second | 46.40 s |
| 110 hurdles | 2651, minus 120.6 per second | 13.68 s |
| 1500 metres | 3116, minus 9.6 per second | 3:40.4 |
| long jump | 198 per metre, minus 564 | 7.90 m |
| shot put | 54.5 per metre, minus 24.5 | 18.80 m |
| discus | 17 per metre, plus 23 | 57.47 m |
| javelin | 11 per metre, plus 109 | 81.00 m |

The seconds are real ones, counting 60 frames. The clock on screen shows a little less: the reason is in [SECRETS AND BUGS](SECRETS-AND-BUGS.html).

## High jump and pole vault

They go by table (0x1E4F and 0x1E5D):

| High jump | Points |
|---|---|
| 1.20 | 79 |
| 1.40 | 293 |
| 1.60 | 493 |
| 1.80 | 680 |
| 2.00 | 857 |
| 2.20 | 1,025 |
| 2.40 | 1,186, which cannot be won |

| Pole vault | Points | Pole vault | Points |
|---|---|---|---|
| 3.00 | 528 | 4.20 | 859 |
| 3.20 | 587 | 4.40 | 909 |
| 3.40 | 644 | 4.60 | 957 |
| 3.60 | 700 | 4.80 | 1,005 |
| 3.80 | 754 | 5.00 | 1,052 |
| 4.00 | 807 | 5.20 | 1,098, which cannot be won |

With 1,000 points or more in an event, the crowd applauds.

## A whole decathlon

Played by a program that changes key every three frames, some twenty times a second:

| Event | Points | Total |
|---|---|---|
| 100 metres | 1,287 | 1,287 |
| long jump | 1,129 | 2,416 |
| shot put | 1,088 | 3,504 |
| high jump, up to 2.20 | 1,025 | 4,529 |
| 400 metres | 1,353 | 5,882 |
| 110 hurdles | 1,153 | 7,035 |
| discus | 1,067 | 8,102 |
| pole vault, up to 4.80 | 1,005 | 9,107 |
| javelin | 1,073 | 10,180 |
| 1500 metres | 1,065 | **11,245** |

![the end](imagenes/final.png)

It is not the maximum: in the pole vault 5.00 can be cleared too.
