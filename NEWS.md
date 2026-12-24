# slotauditr 0.1.1

* Repairs two errors in 0.1.0: `sa_studies()` can read the list of studies that slotaudit.com serves (`https://slotaudit.com/data/v1/studies.json`), and `sa_stated_rtp()` returns an empty vector with a message, not an error, for a study whose demo states no RTP per mode.
