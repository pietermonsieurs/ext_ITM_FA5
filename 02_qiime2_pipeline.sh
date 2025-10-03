## move to the correct directory
cd /Users/pmonsieurs/programming/ext_ITM_FA5/

# Activate QIIME 2 environment
conda activate qiime2-amplicon-2024.10

##### STEP 1: import data #####

## tabulate the metadata
qiime metadata tabulate \
  --m-input-file data/metadata_schisto.txt \
  --o-visualization results/qiime/sample-metadata.qzv


## import data 
qiime tools import \
  --type 'SampleData[PairedEndSequencesWithQuality]' \
  --input-path data/manifest.txt \
  --output-path results/qiime/paired-end-demux.qza \
  --input-format PairedEndFastqManifestPhred33V2

## PairedEndFastqManifestPhred33V2: Phred33 is the most widely used quality score, only
## sequencing done on older machines (before 2011) will use Phred64.
## PairedEndSequencesWithQuality: for paired-end demultiplexed sequences with quality scores (= fastq)
## default illumina naming --> CasavaOneEightSingleLanePerSampleDirFmt might be interesting - no manifest needed!

## inspect read quality to determine the settings in the next step, where the
## p-trunc-l and p-trunc-r need to be defined
cd results/qiime/
qiime demux summarize \
  --i-data paired-end-demux.qza \
  --o-visualization paired-end-demux.qzv


##### STEP 2: merge pairs and do quality control on the overlap #####

## mering PE data
qiime dada2 denoise-paired \
  --i-demultiplexed-seqs paired-end-demux.qza \
  --p-trim-left-f 0 \
  --p-trunc-len-f 225 \
  --p-trim-left-r 0 \
  --p-trunc-len-r 222 \
  --p-n-threads 4 \
  --o-table table.qza \
  --o-representative-sequences rep-seqs-dada2.qza \
  --o-denoising-stats stats.qza

## do visualisation of the stats
qiime metadata tabulate \
  --m-input-file stats.qza \
  --o-visualization stats.qzv

## or, if you want to do the visualisation yourself in R, export
## the data to a text file
qiime tools export \
  --input-path stats.qza \
  --output-path exported_stats


## merge the different sequences into ASV (insteads of OTUs)
qiime feature-table summarize-plus \
  --i-table table.qza \
  --m-metadata-file ../../data/metadata_schisto.txt \
  --o-summary asv-table.qzv \
  --o-sample-frequencies sample-frequencies.qza \
  --o-feature-frequencies asv-frequencies.qza


#### STEP 3: filter samples and ASVs based on quality criteria #####

## tabulate sequences - optinonal if you want to see the sequences and their
## counts, but not needed in subsequent steps
qiime feature-table tabulate-seqs \
  --i-data rep-seqs-dada2.qza \
  --m-metadata-file asv-frequencies.qza \
  --o-visualization asv-seqs.qzv


## create a rarefaction curve to help in deciding how many reads per sample
## you should retain
qiime diversity alpha-rarefaction \
  --i-table table.qza \
  --p-max-depth 54000 \
  --m-metadata-file ../../data/metadata_schisto.txt \
  --o-visualization alpha-rarefaction.qzv

## filter samples with < 20,000 reads, whic is in this case all samples. this is
## the rarefaction curve
## choosing a value that is as high as possible (so you retain more sequences per sample) 
## while excluding as few samples as possible.
qiime feature-table filter-samples \
  --i-table table.qza \
  --p-min-frequency 20000 \
  --o-filtered-table asv-table-minfreq20000.qza

## quality filter on the ASVs by removing those samples 
## with too little sequences or remove ASVs which are 
## only present in a limited number of samples
qiime feature-table filter-features \
  --i-table asv-table-minfreq20000.qza \
  --p-min-samples 5 \
  --o-filtered-table asv-table-minfreq20000-minsamples5.qza

## based on the frequency table of the ASV by sample matrix, only select those
## sequences that are still present in the table
qiime feature-table filter-seqs \
  --i-data rep-seqs-dada2.qza \
  --i-table asv-table-minfreq20000-minsamples5.qza \
  --o-filtered-data asv-seqs-minfreq20000-minsamples5.qza


#### STEP 4: taxonomic classification using pre-built classifier #####

mkdir silva_classifier_prebuilt
cd silva_classifier_prebuilt
wget https://data.qiime2.org/2023.2/common/silva-138-99-515-806-nb-classifier.qza

## run the classifier
qiime feature-classifier classify-sklearn \
  --i-classifier silva_classifier_prebuilt/silva-138-99-nb-classifier.qza \
  --i-reads asv-seqs-minfreq20000-minsamples5.qza \
  --o-classification asv-taxonomy-minfreq20000-minsamples5.qza

## expor the taxonomy
qiime metadata tabulate \
  --m-input-file asv-taxonomy-minfreq20000-minsamples5.qza \
  --o-visualization asv-taxonomy-minfreq20000-minsamples5.qzv

## visualize the taxonomy using barplot
qiime taxa barplot \
  --i-table asv-table-minfreq20000-minsamples5.qza \
  --i-taxonomy asv-taxonomy-minfreq20000-minsamples5.qza \
  --m-metadata-file ../../data/metadata_schisto.txt \
  --o-visualization taxa-bar-plots.qzv



##### STEP 5: phylogenetic tree #####
# optional step: you can also run diversity metrics without a tree, but
# for phylogeny-based metrics (e.g. Faith's PD, UniFrac) you need a tree
qiime phylogeny align-to-tree-mafft-fasttree \
  --i-sequences asv-seqs-minfreq20000-minsamples5.qza \
  --o-alignment asv-seqs-minfreq20000-minsamples5_aligned.qza \
  --o-masked-alignment asv-seqs-minfreq20000-minsamples5_aligned_masked.qza \
  --o-tree asv-minfreq20000-minsamples5_unrooted_tree.qza \
  --o-rooted-tree asv-minfreq20000-minsamples5_rooted_tree.qza


##### STEP 6: diversity analyses #####

## extract QIIME2 diverstiy metrics. Can afterwards be compared with 
## the output you might get from R. This is both the alpha and beta diversity
qiime diversity core-metrics-phylogenetic \
  --i-phylogeny asv-minfreq20000-minsamples5_rooted_tree.qza \
  --i-table asv-table-minfreq20000-minsamples5.qza \
  --p-sampling-depth 20000 \
  --m-metadata-file ../../data/metadata_schisto.txt \
  --output-dir core-metrics-results

## view the alpha diversity in a boxplot way
qiime diversity alpha-group-significance \
  --i-alpha-diversity core-metrics-results/shannon_vector.qza \
  --m-metadata-file ../../data/metadata_schisto.txt \
  --o-visualization core-metrics-results/shannon-group-significance.qzv

## view beta diversity
qiime tools view core-metrics-results/weighted_unifrac_emperor.qzv

#### STEP 7: export to text files for visualisation in R #####

## Export ASV table and representative sequences
qiime tools export \
  --input-path asv-table-minfreq20000-minsamples5.qza \
  --output-path export/

biom convert \
  -i export/feature-table.biom \
  -o export/feature-table.tsv \
  --to-tsv

## export the taxonomy
qiime tools export \
  --input-path asv-taxonomy-minfreq20000-minsamples5.qza \
  --output-path export/

## export the representative sequences
qiime tools export \
  --input-path asv-seqs-minfreq20000-minsamples5.qza \
  --output-path export/


## export all the diversity metrices. Problem: exports
## everything to a generic name!
qiime tools export \
  --input-path core-metrics-results/faith_pd_vector.qza \
  --output-path export/diversity-metrics/
mv export/diversity-metrics/alpha-diversity.tsv export/diversity-metrics/alpha_faith_pd.tsv

## same approach but now for all the alpha diversity metrices
## combined into one for loop
for index in faith_pd shannon evenness observed_features; do 
    echo ${index}
    qiime tools export \
    --input-path core-metrics-results/${index}_vector.qza \
    --output-path export/diversity-metrics/
    mv export/diversity-metrics/alpha-diversity.tsv export/diversity-metrics/${index}.tsv
done

