# CLIP_pipeline

Almost entirely based on racoon-clip (https://github.com/ZarnackGroup/racoon_clip/tree/main/racoon_clip), but compatible with Digital Alliance Canada compute nodes. 

The pipeline does the following:
- filter raw fastq reads based on UMI quality
- extract UMIs and remove adapters with Flexbar
- split chimeric and non-chimeric reads based on whether the first 24nt of the read aligned with the miRNA genome (currently from miRGeneDB 3.0)
- alignment of chimeric and non-chimeric reads with STAR
- deduplication based on UMI tags in read header
- filtering of chimeric reads for a specific miRNA (this step is not performed by the original racoon-clip)
- PureClip peak calling on chimeric and non-chimeric reads separately, without a control file included (to do: compare with using a control)

# changes made 4 Dec 2026
Use miRbase instead of the miRGeneDB to standardise miR names
Get the correct miR name in the bed file for filtering, and then re-run pureclip on filtered bams

I also noticed that the way crosslinks are detected and BigWigs are from BAM files differs between Busch et. al and the current version of racoon-clip.
I tested both ways, running all the way through to Binding Site Finder, and the result is pretty much the same (same number of binding sites, bigwig files in IGV look the same).

Dec 12 2026 - slight bug fix in 13-get-crosslinks



