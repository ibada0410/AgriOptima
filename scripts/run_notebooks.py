"""Execute COPIES of the original notebooks in an isolated folder to get reference outputs.

    pip install nbclient==0.11.0 nbformat==5.11.1 ipykernel==7.4.0
    python scripts/run_notebooks.py . <new-scratch-folder>
    python scripts/compare_with_notebooks.py <new-scratch-folder>
"""
import shutil
import sys
import time
from pathlib import Path

import nbformat
from nbclient import NotebookClient

repo = Path(sys.argv[1]).resolve()
work = Path(sys.argv[2]).resolve()
if work.exists() and any(work.iterdir()):
    sys.exit(f"{work} is not empty; choose a new folder.")
(work / "notebooks").mkdir(parents=True, exist_ok=True)
(work / "data" / "raw").mkdir(parents=True, exist_ok=True)
for n in ("weather_daily.csv.gz", "yields.csv", "soil_points.csv"):
    shutil.copy(repo / "data" / "raw" / n, work / "data" / "raw" / n)

for name in ("00_data_prep", "01_kriging_soil", "02_yield_model"):
    nb = nbformat.read(repo / "notebooks" / f"{name}.ipynb", as_version=4)
    t = time.time()
    NotebookClient(nb, timeout=900, kernel_name="python3",
                   resources={"metadata": {"path": str(work / "notebooks")}}).execute()
    nbformat.write(nb, work / "notebooks" / f"{name}.executed.ipynb")
    print(f"{name}: ok in {time.time() - t:.1f}s", flush=True)
