# Fifty thousand spins, one by one

In December 2026 I counted 50,000 spins of the slot Big Bass Bonanza in
the studio’s own free demo, and kept what each one cost and what it paid
back. They come with this package, so nothing below needs a connection.
The credits are play money.

``` r

library(slotauditr)
big_bass_bonanza
#> SlotAudit rounds: 50000 paid rounds, modes: standard
#> Study: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins
#>      mode session round debit_credits return_credits free_spin_steps
#>  standard       1     1           0.1            0.0               0
#>  standard       1     2           0.1            0.2               0
#>  standard       1     3           0.1            0.0               0
#>  standard       1     4           0.1            0.1               0
#>  standard       1     5           0.1            0.0               0
#>  standard       1     6           0.1            0.0               0
#> ... 49994 more rows
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)
```

## What did the spins pay back?

``` r

sa_return(big_bass_bonanza)
#> Return of the counted rounds: 91.05%
#> 50000 paid rounds
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)
```

The demo states 96.71%. My count came out lower, and that proves less
than it seems. The 95% range around the count holds the stated figure:

``` r

subset(as.data.frame(slot_studies), game == "Big Bass Bonanza",
       c(stated_rtp_percent, observed_return_percent, observed_return_ci95_low, observed_return_ci95_high))
#>   stated_rtp_percent observed_return_percent observed_return_ci95_low
#> 1              96.71                   91.05                    85.18
#>   observed_return_ci95_high
#> 1                     96.96
```

## What does one spin do?

``` r

times <- with(big_bass_bonanza, return_credits / debit_credits)
c(nothing = mean(times == 0), part = mean(times > 0 & times < 1), its_cost = mean(times == 1), more = mean(times > 1))
#>  nothing     part its_cost     more 
#>  0.87128  0.03856  0.01818  0.07198
median(times)
#> [1] 0
mean(times)
#> [1] 0.91054
```

The middle spin pays nothing. The average spin pays back 91% of its
cost. Both are true, and the gap between them is what these rows are
good for.

## Who carries the average?

``` r

best <- sort(times, decreasing = TRUE)
sum(best[1:500]) / sum(best)
#> [1] 0.6574121
```

The best 500 spins, one in a hundred, hold 66% of all the money that
came back. The largest one paid 303.5 times its cost.

``` r

x <- sort(unique(times[times > 0]))
share <- vapply(x, function(at) mean(times >= at), numeric(1))
plot(x, share, log = "xy", type = "s", lwd = 2, yaxt = "n", ylab = "",
     xlab = "Spins that paid back at least this many times their cost")
axis(2, at = 1 / c(10, 100, 1000, 10000), labels = c("1 in 10", "1 in 100", "1 in 1,000", "1 in 10,000"), las = 1)
```

![Share of spins that paid back at least a given multiple of their cost,
on two logarithmic axes. The line slopes down slowly, from about one
spin in eight at the smallest win to one spin in 50,000 at the
largest.](fifty-thousand-spins_files/figure-html/tail-1.png)

On these axes a bell curve would fall off a cliff. This is a slope: very
large wins are rare, and they still turn up.

## How many spins does the average need?

``` r

running <- with(big_bass_bonanza, 100 * cumsum(return_credits) / cumsum(debit_credits))
plot(100:50000, running[100:50000], log = "x", type = "l", lwd = 2, las = 1,
     xlab = "Spins so far", ylab = "Paid back so far, in percent")
abline(h = 96.71, lty = 2, col = "blue")
text(100, 96.71, "stated: 96.71", col = "blue", adj = c(0, -0.6))
```

![The return of all spins so far, against the number of spins on a
logarithmic axis. The line swings widely in the first thousand spins,
calms down slowly and ends at 91 percent, below the dashed line of the
stated 96.71
percent.](fifty-thousand-spins_files/figure-html/running-1.png)

``` r

round(running[c(100, 1000, 10000, 50000)], 1)
#> [1] 15.5 96.3 85.9 91.1
```

After 50,000 spins it still moves: the largest spin alone is worth 0.6
points of the final figure.

## What do 100 spins do?

``` r

stretches <- sa_stretches(big_bass_bonanza, size = 100)
stretches
#> Returns of 500 consecutive runs of 100 paid rounds (mode standard), percent of cost
#> min 6.0 | 5% 16.0 | median 73.8 | 95% 228.6 | max 427.5
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)
mean(stretches > 100)
#> [1] 0.344
```

``` r

hist(as.numeric(stretches), breaks = 60, col = "gold", las = 1, main = "",
     xlab = "What 100 spins paid back, in percent of their cost", ylab = "Runs of 100 spins")
abline(v = 100, lty = 2, col = "blue")
text(100, 50, "money back", col = "blue", adj = c(-0.1, 0.5))
```

![Histogram of the return of 500 runs of 100 spins. Most runs paid back
less than they cost; a long tail to the right holds the few that paid
back several times their
cost.](fifty-thousand-spins_files/figure-html/stretches-1.png)

The middle run of 100 spins paid back 74% of its cost, and 34 in 100
ended ahead.

## Does a 95% range hold what it promises?

The other data set, `slot_studies`, has one row for each of the 62 ways
of playing in my first 23 studies. For 57 of them the game or its studio
states the return, so there is a figure to hold my count against.

``` r

inside <- with(slot_studies, stated_rtp_percent >= observed_return_ci95_low &
                             stated_rtp_percent <= observed_return_ci95_high)
table(inside)
#> inside
#> FALSE  TRUE 
#>    11    46
```

A range that holds the truth 95 times in 100 would miss about 3 of 57.
Mine miss 11. They come from drawing whole sessions again at random, and
no draw can hold a large win that never landed, so on data like this
they tend to sit too low. If you teach intervals: build a better one,
and mark it against the stated figures.

## What the spins cannot tell

They are demo spins of one game. They do not prove its true return, and
they say nothing about the version a casino runs.
[`sa_studies()`](https://slotaudit.github.io/slotauditr/reference/sa_studies.md)
lists every study there is today and
[`sa_rounds()`](https://slotaudit.github.io/slotauditr/reference/sa_rounds.md)
reads its rounds; each one has a page at
<https://slotaudit.com/studies>, and the method is at
<https://slotaudit.com/methodology>. If you use the data, name SlotAudit
and link the study page.
