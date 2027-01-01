# The Mosaic Architecture of Continental Lithosphere

*Tolulope Olugboji¹²\**, *Jean-Joel Legre¹†*, *Steve Carr¹†*, *Zachary Sudholz³⁴*, *Lauren Waszek⁵*

¹ Department of Earth and Environmental Sciences, University of Rochester, USA  
² Department of Electrical and Computer Engineering, University of Rochester, USA  
³ Bullard Laboratories, Department of Earth Sciences, University of Cambridge, Cambridge, UK  
⁴ Research School of Earth Sciences, The Australian National University, Canberra ACT, Australia  
⁵ Department of Physics, James Cook University, Townsville QLD, Australia  
*\* Corresponding author: tolulope.olugboji@rochester.edu*  
*† These authors contributed equally to this work.*

**Keywords:** Continents | Mantle Discontinuity | Metasomatism | Craton Stability

---

This repository contains the code and data that reproduce the manuscript's figures. Clone it with its one
submodule:

```
git clone --recursive https://github.com/OlugbojiLab/GlobalUMDTax.git
```

## Reproducing the figures

- **[`PlotScripts/figure_index.csv`](PlotScripts/figure_index.csv)** lists every figure of the manuscript (main text
  and Supplementary Information) with the script that makes it, where the output is written, and whether that output
  has been checked against the manuscript's figure.
- **[`PlotScripts/Tools/compare_with_submitted.py`](PlotScripts/Tools/compare_with_submitted.py)** compares the
  outputs with a folder of the manuscript's figure files and prints a table, one line per figure.
- **[`PlotScripts/README.md`](PlotScripts/README.md)** explains how to run the scripts (MATLAB and Python) and
  cites the published data sets they use.
- **[`PlotScripts/Final/README.md`](PlotScripts/Final/README.md)** describes each figure's script.
