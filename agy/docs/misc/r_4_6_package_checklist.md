# R 4.0 to R 4.6.2 Package Migration Checklist

Packages previously installed in `/Library/Frameworks/R.framework/Versions/4.0/Resources/library` that are not currently installed in R `4.6.2`.

## Core Data / Tidyverse / Workflow

- [ ] *tidyverse*: Core data science suite (`dplyr`, `tidyr`, `readr`, etc.)
- [ ] *furrr*: Parallel mapping functions using `future`
- [ ] *slider*: Rolling and sliding window calculations
- [ ] *bench*: High-precision benchmarking of R expressions
- [ ] *progress*: Terminal progress bars for loops
- [ ] *available*: Check R package name availability
- [ ] *IRkernel*: Native R kernel for Jupyter Notebook
- [ ] *data.table*: Fast tabular data manipulation and file I/O
- [ ] *janitor*: Clean column names and build frequency tables
- [ ] *here*: Project-relative file paths
- [ ] *covr*: Test coverage reporting for R packages
- [ ] *remotes*: Install R packages from remote repositories
- [ ] *tidytext*: Tidy text mining and tokenization
- [ ] *mice*: Multivariate imputation for missing data
- [ ] *conflicted*: Explicit conflict resolution for duplicate function names
- [ ] *hunspell*: Spell-checking and morphological analysis

## Plotting, Graphics & Colour

- [ ] *patchwork*: Combine multiple `ggplot2` plots into layouts
- [ ] *ggdist*: Visualizations of distributions and uncertainty
- [ ] *ggtext*: Markdown and HTML text rendering in `ggplot2`
- [ ] *ggalt*: Extra geoms, coordinates, and scales for `ggplot2`
- [ ] *ggfx*: Pixel filters and shaders for `ggplot2`
- [ ] *ambient*: Multidimensional procedural noise generator
- [ ] *gifski*: Fast animated GIF encoder
- [ ] *imager*: Image processing and manipulation (`CImg`)
- [ ] *hexSticker*: Generate hexagon stickers for R packages
- [ ] *colorfindr*: Extract dominant colour palettes from images
- [ ] *wesanderson*: Wes Anderson movie colour palettes
- [ ] *palmerpenguins*: Palmer Archipelago penguin example dataset
- [ ] *tidytuesdayR*: Download weekly TidyTuesday datasets
- [ ] *ggridges*: Ridgeline plots in `ggplot2`
- [ ] *ggrepel*: Non-overlapping text labels in `ggplot2`
- [ ] *ggforce*: Extra geoms, facets, and annotations for `ggplot2`
- [ ] *ggraph*: Grammar of graphics for networks and trees
- [ ] *cowplot*: Publication themes and plot grid alignment
- [ ] *viridis*: Colourblind-friendly perceptually uniform palettes
- [ ] *plotly*: Interactive web graphics via Plotly.js
- [ ] *magick*: Image manipulation via ImageMagick
- [ ] *showtext*: Use custom system and web fonts in plots
- [ ] *colorBlindness*: Colourblindness simulation plots (superseded by `colorspace`)
- [ ] *colorblindr*: GitHub-only colourblindness plot simulator (superseded)
- [ ] *emo*: GitHub-only emoji helper for R Markdown
- [ ] *bunny*: GitHub-only helper wrappers around `magick`

## R Markdown, Documents, Tables & Shiny

- [ ] *blogdown*: Build Hugo websites with R Markdown
- [ ] *distill*: Scientific and technical web articles
- [ ] *postcards*: Simple single-page personal websites
- [ ] *xaringan*: HTML5 presentation slides via remark.js
- [ ] *pagedown*: Paginated HTML-to-PDF documents via Chrome
- [ ] *vitae*: Curriculum vitae templates for R Markdown
- [ ] *officedown*: Enhanced Word and PowerPoint R Markdown output
- [ ] *prettydoc*: Lightweight themed HTML documents
- [ ] *rmdformats*: Custom HTML templates for R Markdown
- [ ] *flextable*: Formatted tables for Word, PowerPoint, and HTML
- [ ] *kableExtra*: Styled HTML and LaTeX tables with `kable`
- [ ] *shinymaterial*: Material Design UI components for Shiny
- [ ] *shinythemes*: Bootswatch themes for Shiny apps
- [ ] *bookdown*: Author books and long documents with R Markdown
- [ ] *DT*: Interactive HTML data tables via DataTables
- [ ] *officer*: Programmatic Word and PowerPoint document editing

## Bioinformatics / Genomics / Phylogenetics

- [ ] *ape*: Phylogenetics and evolutionary tree analysis
- [ ] *HardyWeinberg*: Hardy-Weinberg equilibrium tests and plots
- [ ] *BiocManager*: Install and manage Bioconductor packages
- [ ] *BiocVersion*: Track installed Bioconductor release version
- [ ] *Biobase*: Base data structures for Bioconductor
- [ ] *Biostrings*: Fast DNA, RNA, and protein string manipulation
- [ ] *BSgenome*: Infrastructure for full reference genome sequences
- [ ] *BSgenome.Hsapiens.UCSC.hg38*: Human reference genome (`hg38`) sequences
- [ ] *GenomicRanges*: Genomic interval representation and overlap queries
- [ ] *GenomicAlignments*: Short-read sequence alignment representation
- [ ] *Rsamtools*: Read and manipulate BAM/BCF/FASTA files
- [ ] *Rhtslib*: C `HTSlib` library for sequencing formats
- [ ] *rtracklayer*: Import/export BED, GFF, and BigWig tracks
- [ ] *SummarizedExperiment*: Matrix-like assay containers with genomic metadata
- [ ] *sim.vcf*: Local package to simulate VCF variants in HWE

## Spatial / Mapping & Web / APIs

- [ ] *leaflet*: Interactive web maps via Leaflet.js
- [ ] *osmdata*: Query OpenStreetMap data via Overpass API
- [ ] *osmextract*: Download and read OpenStreetMap extract files
- [ ] *sf*: Simple Features vector spatial data
- [ ] *raster*: Gridded spatial raster data analysis
- [ ] *sp*: Legacy spatial classes and methods
- [ ] *gmailr*: Access the Gmail REST API
- [ ] *polite*: Ethical web scraping respecting `robots.txt`
- [ ] *Rcrawler*: Multi-threaded web crawler and scraper
- [ ] *scholar*: Retrieve citation metrics from Google Scholar
- [ ] *spotifyr*: Access the Spotify Web API
- [ ] *googledrive*: Interact with Google Drive files
- [ ] *googlesheets4*: Read and write Google Sheets
- [ ] *httr*: Legacy HTTP client (superseded by `httr2`)

## C++ / Build Headers & Local Packages

- [ ] *BH*: Boost C++ header files
- [ ] *AsioHeaders*: Asio C++ networking header files
- [ ] *RcppArmadillo*: C++ linear algebra via Armadillo
- [ ] *RcppEigen*: C++ linear algebra via Eigen
- [ ] *RcppThread*: R-safe multithreading in C++
- [ ] *RcppAlgos*: Fast combinatorics and number theory algorithms
- [ ] *caTools*: Moving window stats, GIFs, and ROC AUC
- [ ] *xmlparsedata*: Parse R source code into XML trees
- [ ] *eightdegrees*: Local package (being upgraded in this workspace)
- [ ] *rrugby*: Local R package
