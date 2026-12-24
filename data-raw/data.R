# Makes data/big_bass_bonanza.rda and data/slot_studies.rda from release 1.7.0 of
# https://github.com/slotaudit/slotaudit-data. Run it in the package folder with
# SLOTAUDIT_DATA set to a checkout of that release (tag v1.7.0) and the package loaded.
big_bass_bonanza <- sa_rounds("big-bass-bonanza-50000-standard-spins")
slot_studies <- sa_studies()
slot_studies$game <- gsub("\u2013", "-", slot_studies$game)  # CRAN asks for ASCII in data
stopifnot(nrow(big_bass_bonanza) == 50000, nrow(slot_studies) == 62, sum(slot_studies$paid_rounds) == 1878000)
save(big_bass_bonanza, file = "data/big_bass_bonanza.rda", compress = "xz", version = 2)
save(slot_studies, file = "data/slot_studies.rda", compress = "xz", version = 2)
