# merge bam files according to biological group
# if miR-eCLIP, then chimeric bams will be in 10_chimeric_crosslinks
# and nonchimeric reads will be in 9_nonchimeric_dedup
# If regular eCLIP, then reads will be in 5_dedup

##############################################################
# user params

experiment="miR-eCLIP"
base_directory="/home/miav/scratch/Verheyden_GSE242306/"
group_file="/home/miav/Verheyden_GSE242306/merge_groups.txt"
GENOME_DIR="/home/miav/scratch/genomes/mm39/GRCm39.primary_assembly.genome.fa"
mir="Mmu-Mir-181-P1a_5p" # what it's called in miRDB
##############################################################

if [ "$experiment" = "miR-eCLIP" ]; then
    CHIM_INDIR="10_chimeric_crosslinks"
    NONCHIM_INDIR="9_nonchimeric_dedup" #the non-chimeric files can't be filtered for miR
    OUTDIR="10_pureclip"
    mkdir -p $base_directory/$OUTDIR

   cd $base_directory/$OUTDIR

CONDITIONS=$(awk -F',' '{print $1}' "$group_file" | sort -u)

for COND in $CONDITIONS; do
echo "merging for $COND"
    OUTFILE="$COND.merged.bam"

# just for merging the deduped files
#s="$(awk -F',' -v cond="$COND" -v dir="$base_directory/$CHIM_INDIR" '$1==cond {print dir "/" "chimeric." $2 ".dedup.bam"}' "$group_file")"

# for merging the miR filtered files
s="$(awk -F',' -v cond="$COND" -v dir="$base_directory/$CHIM_INDIR" -v mir="$mir" '$1==cond {print dir "/chimeric." $2 "." mir ".bam"}' "$group_file")"

samtools merge -f "chimeric.$OUTFILE" $s
samtools index "chimeric.$OUTFILE"

s="$(awk -F',' -v cond="$COND" -v dir="$base_directory/$NONCHIM_INDIR" '$1==cond {print dir "/" "non.chimeric." $2 ".dedup.bam"}' "$group_file")"

samtools merge -f "non.chimeric.$OUTFILE" $s
samtools index "non.chimeric.$OUTFILE"

done


else # regular eCLIP

INDIR="5_dedup"
OUTDIR="10_pureclip"
mkdir -p $base_directory/$OUTDIR

cd $base_directory/$OUTDIR

CONDITIONS=$(awk -F',' '{print $1}' "$group_file" | sort -u)

for COND in $CONDITIONS; do
    OUTFILE="$COND.merged.bam"

s="$(awk -F',' -v cond="$COND" -v dir="$base_directory/$INDIR" '$1==cond {print dir "/" $2 ".dedup.bam"}' "$group_file")"

samtools merge -f "$OUTFILE" $s
samtools index "$OUTFILE"

done
fi

# pureclip on whatever is in the pureclip directory
for bam_file in $base_directory/"10_pureclip"/*bam; do

file_name="${bam_file##*/}"
base_name="${file_name%%.merged*}"

echo "Performing PureClip on $base_name"

/home/miav/PureCLIP/build/pureclip -i $bam_file -bai $bam_file.bai -g $GENOME_DIR -iv 'chr1;chr2;chr3;' -nt 16 -o $base_name.crosslink_sites.bed -or $base_name.crosslink_regions.bed 

done





















