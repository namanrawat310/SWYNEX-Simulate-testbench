import csv, sys

src, dst = sys.argv[1], sys.argv[2]
fields = ["reset", "enable", "input_a", "input_b", "expected_output"]
lines, errors = [], []

with open(src, newline="") as f:
    for row in csv.DictReader(f):
        bits = ""
        for k in fields:
            v = (row[k] or "").strip()
            if v in ("0", "1"):
                bits += v
            elif v == "":
                bits += "x"          # missing value: do NOT silently turn into 0
            else:
                errors.append(f"{row['case_id']}: {k}='{v}' is not 0/1")
        lines.append(bits)

if errors:
    print("CONSTRAINT VIOLATION:", *errors, sep="\n  ", file=sys.stderr)
    sys.exit(2)

open(dst, "w").write("\n".join(lines) + "\n")
print(f"wrote {len(lines)} vectors -> {dst}")