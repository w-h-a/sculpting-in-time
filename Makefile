.PHONY: numbers dupes decades

# numbers: check that all-time.md runs 1, 2, 3 with no gaps or repeats.
# Usage: make numbers
# Prints each line whose number breaks the run, then the last number reached.
# A clean file prints one line: "all-time.md: 150 entries".
numbers:
	@awk '/^[0-9]+\. / { \
		n = $$1 + 0; want++; \
		if (n != want) { \
			printf "%s:%d: expected %d, found %d\n", FILENAME, FNR, want, n; \
			want = n; \
		} \
	} END { printf "%s: %d entries\n", FILENAME, want }' all-time.md

# dupes: check that no film appears twice within the same list.
# Usage: make dupes
# Compares bare titles, so a repeat with a different director or year still counts.
# Skips Val's list, because a film on both hers and Wes's is not a repeat.
# Prints each repeat with the line it repeats. A clean run prints nothing.
dupes:
	@awk 'FNR == 1 || /^## / { val = 0 } \
	/^\*\*Val:\*\*/ { val = 1 } \
	/^[0-9]+\. / { \
		if (val) next; \
		line = $$0; \
		sub(/^[0-9]+\. /, "", line); \
		gsub(/\*\*/, "", line); \
		if (!sub(/ *\([^()]*\) *$$/, "", line)) \
			sub(/, [^,]*, [^,]*$$/, "", line); \
		key = FILENAME "|" tolower(line); \
		if (key in seen) \
			printf "%s:%d: duplicate of line %d: %s\n", FILENAME, FNR, seen[key], line; \
		else \
			seen[key] = FNR; \
	}' all-time.md by-decade.md by-genre.md by-year-part-1.md by-year-part-2.md

# decades: check that each film in by-decade.md sits under its decade heading.
# Usage: make decades
# Reads the year after the last comma, so "1949–53" counts as 1953.
# Prints each misplaced or yearless entry. A clean run prints nothing.
decades:
	@awk '/^## [0-9][0-9][0-9][0-9]s/ { dec = substr($$2, 1, 4) + 0; next } \
	/^[0-9]+\. / { \
		if (!dec) next; \
		p = $$0; \
		sub(/.*,[ \t]*/, "", p); \
		year = 0; \
		while (match(p, /[0-9]+/)) { \
			tok = substr(p, RSTART, RLENGTH); \
			if (length(tok) == 4) year = tok + 0; \
			else if (length(tok) == 2 && year) year = year - (year % 100) + (tok + 0); \
			p = substr(p, RSTART + RLENGTH); \
		} \
		if (!year) { \
			printf "%s:%d: no year found: %s\n", FILENAME, FNR, $$0; \
			next; \
		} \
		if (year < dec || year > dec + 9) \
			printf "%s:%d: %ds section holds a %d film: %s\n", FILENAME, FNR, dec, year, $$0; \
	}' by-decade.md
