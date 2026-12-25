# Does a slot remember the last spin?

A spin pays, and you think the slot will now take it back. Or ten spins
pay nothing, and the next one has to be yours. Both ideas say that the
random number generator (RNG) of a slot has a memory. This article looks
for that memory in every standard spin SlotAudit has counted, and at the
end you can test a hunch of your own.

The questions below were written down before their outcomes were looked
at, but after most of these spins had been counted. The spins were
played in the studio’s free demo, with play money, and they say nothing
about any casino. The answers in plain words are on [How does the RNG of
a slot work?](https://slotaudit.com/guides/how-does-a-slot-rng-work)

In class this is a test of independence on real data. Let everybody
write down what they expect before they run a chunk.

## The spins

Every study is read from the open data, some 70 MB in all, once per R
session. Set the option `slotauditr.cache` to a folder of your own to
keep the files longer.

``` r

library(slotauditr)

studies <- subset(sa_studies(), mode == "standard")
spins <- do.call(rbind, Map(function(study, game) {
  r <- sa_rounds(study, mode = "standard")
  data.frame(slot = game, session = r$session, times = r$return_credits / r$debit_credits)
}, studies$study, studies$game))

spins$paid <- spins$times > 0                                # the spin paid something, however little
sitting <- paste(spins$slot, spins$session)                  # a session is never joined to the next one
spins$place <- ave(spins$times, sitting, FUN = seq_along) - 1   # 0 is the first spin of a session
before <- function(x) ifelse(spins$place == 0, NA, c(NA, head(x, -1)))   # the same thing, one spin earlier

dead <- ave(as.numeric(spins$paid), sitting, FUN = function(paid) seq_along(paid) - cummax(seq_along(paid) * paid))
spins$last <- before(spins$times)                            # what the spin before it paid, in bets
spins$dead_before <- before(dead)                            # dead spins in a row just before it

c(spins = nrow(spins), slots = length(unique(spins$slot)), sessions = length(unique(sitting)))
#>    spins    slots sessions 
#>  1300000       23     1372
round(100 * mean(spins$paid), 1)                             # of every 100 spins, how many paid something
#> [1] 26.2
```

## After a spin that paid something, and after an empty one

Take every spin that followed a spin that paid something, and count how
many of them paid something too. Do the same for every spin that
followed an empty one. A slot without a memory gives the same share
twice. Paying something is not the same as winning: a spin that gave
back less than it cost counts here as one that paid.

Slots differ, and that is a trap: on a slot that pays often, a paying
spin is more often followed by another. So each slot is held against
itself only, and the differences are added up after that. When 0 lies
between `from` and `to`, the 95% range of the difference, luck is enough
to explain what is left.

``` r

ask <- function(came_before, first_place = 1) {
  use <- spins$place >= first_place
  count <- function(what) tapply(as.numeric(what[use]), spins$slot[use], sum)
  a <- count(came_before); b <- count(!came_before)
  p <- count(came_before & spins$paid) / a; q <- count(!came_before & spins$paid) / b
  data.frame(slot = names(a), after = c(a), share_after = c(100 * p), share_others = c(100 * q), difference = c(100 * (p - q)),
             error = c(100 * sqrt(p * (1 - p) / a + q * (1 - q) / b)), weight = c(a * b / (a + b)), row.names = NULL)
}
together <- function(slots) {
  w <- slots$weight / sum(slots$weight)
  gap <- sum(w * slots$difference); error <- sqrt(sum(w^2 * slots$error^2))
  data.frame(after = sum(slots$after), share_after = sum(w * slots$share_after), share_others = sum(w * slots$share_others),
             difference = gap, from = gap - 1.96 * error, to = gap + 1.96 * error)
}

after_paying <- ask(spins$last > 0)
answers <- rbind("a spin that paid" = together(after_paying),
                 "a spin that paid 20x or more" = together(ask(spins$last > 20 - 1e-9)),
                 "10 dead spins or more" = together(ask(spins$dead_before >= 10, first_place = 10)))
print(answers, digits = 4)
#>                               after share_after share_others difference    from
#> a spin that paid             340045       28.90        28.90  0.0001873 -0.1779
#> a spin that paid 20x or more   9571       24.54        24.40  0.1395803 -0.7003
#> 10 dead spins or more        122817       17.04        16.96  0.0766080 -0.1543
#>                                  to
#> a spin that paid             0.1782
#> a spin that paid 20x or more 0.9795
#> 10 dead spins or more        0.3075
```

`after` is the number of spins that came after it; the two shares are
spins that paid something, in 100.

## Slot by slot

The same question for every slot on its own: how much more or less often
the next spin paid something after a spin that paid than after an empty
one, with the 95% range. About one slot in twenty falls outside its
range by luck alone.

``` r

own <- after_paying[order(after_paying$difference), ]
y <- seq_len(nrow(own))
plot(own$difference, y, xlim = range(own$difference - 1.96 * own$error, own$difference + 1.96 * own$error), type = "n", yaxt = "n",
     ylab = "", xlab = "difference in paid spins, out of 100", bty = "n")
abline(v = 0, col = "#10131F")
segments(own$difference - 1.96 * own$error, y, own$difference + 1.96 * own$error, y, col = "#A9B4F5", lwd = 3)
points(own$difference, y, pch = 19, col = "#2747F5")
axis(2, at = y, labels = own$slot, las = 1, tick = FALSE, cex.axis = 0.8)
```

![One line for each slot: how much more or less often the next spin paid
something after a spin that paid than after an empty one, with its 95%
range. The ranges lie around
zero.](does-a-slot-remember_files/figure-html/slots-1.png)

``` r

sum(abs(own$difference) > 1.96 * own$error)                  # slots outside their own range
#> [1] 1
```

## Long streaks of dead spins

Thirty spins in a row that pay nothing feel like a slot with a grudge. A
draw without a memory makes such streaks too, and how many can be worked
out. In a session of n spins, with a share q of dead spins, it makes q^k
× (1 + (n − k) × (1 − q)) streaks of k or longer on average.

``` r

n <- c(table(factor(sitting, unique(sitting))))
q <- (1 - tapply(spins$paid, spins$slot, mean))[spins$slot[spins$place == 0]]
ends <- !spins$paid & c(spins$paid[-1] | spins$place[-1] == 0, TRUE)      # the last dead spin of a streak
sapply(c("10" = 10, "20" = 20, "30" = 30), function(k)
  c(counted = sum(dead[ends] >= k), `a draw without memory` = round(sum(ifelse(n >= k, q^k * (1 + (n - k) * (1 - q)), 0)))))
#>                          10   20  30
#> counted               20325 3370 744
#> a draw without memory 20235 3373 739
max(dead)                                                    # the longest streak
#> [1] 83
spins$slot[which.max(dead)]
#> [1] "Big Bass Trophy Catch"
```

## Your own hunch

Change the first line and run it again. You can use `last` (what the
spin before paid, in bets), `dead_before` (how many dead spins in a row
came just before) and `place` (how far into the session, 0 is the first
spin). As an example it asks about a spin that paid something, but less
than the bet: the screen may call it a win, and you still lost.

``` r

hunch <- spins$last > 0 & spins$last < 1
# hunch <- spins$dead_before == 3          # exactly three dead spins in a row
# hunch <- spins$last >= 5                 # the last spin paid 5 times the bet or more
# hunch <- spins$place %% 100 == 99        # every hundredth spin of a session

print(together(ask(hunch)), digits = 4)
#>    after share_after share_others difference    from      to
#> 1 184328       30.82        30.97    -0.1449 -0.3736 0.08386
```

One warning: of every twenty hunches you try, about one falls outside
its range by luck alone. Write down what you expect first, and be hard
on anything you find afterwards.

## What the spins cannot tell

A test lab reads the code of a game. Here only the results of the spins
are known, so a memory too weak to show in this many spins would be
missed.
