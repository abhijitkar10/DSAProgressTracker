import json
import os

app_support = os.path.expanduser("~/Library/Application Support/DSAProgressTracker/questions.json")

with open(app_support, "r") as f:
    questions = json.load(f)

# Find the question "Reverse Pairs" and "Count Inversions"
rp_idx = -1
ci_idx = -1

for i, q in enumerate(questions):
    title = q["title"].lower()
    if "reverse pairs" in title:
        rp_idx = i
    if "count inversions" in title:
        ci_idx = i

if rp_idx != -1 and ci_idx != -1:
    rp_q = questions.pop(rp_idx)
    # Recalculate ci_idx after pop because it might have shifted if rp_idx < ci_idx
    if rp_idx < ci_idx:
        ci_idx -= 1
    
    questions.insert(ci_idx + 1, rp_q)
    
    with open(app_support, "w") as f:
        json.dump(questions, f, indent=4)
    print(f"Moved Reverse Pairs to after Count Inversions.")
else:
    print(f"Could not find one of the questions. RP: {rp_idx}, CI: {ci_idx}")
