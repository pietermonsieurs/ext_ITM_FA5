## overall suggestion: good idea to keep track of all your comments and copy 
## them to a text file or something alike (pro-tip: you can also try to install
## something like studio visual code)

## go to the home directory
cd ~

## create the source directory for saving all the data from this training
mkdir microbiome_training

## move into that directory in order to create new subsdirectoies, but
## first check in which directory you are
pwd

## create three different directories to save all the information from
## this training
mkdir bin
mkdir data
mkdir results

## go inside the data directory and create the fastq directories to 
## store the raw sequencing data
cd data
mkdir fastq

## you can also create directly the fastq directory using the -p option
cd ~/microbiome_training/
mkdir -p data/fastq


## download the metadata to the data directory and visualize it. The metadata
## can be found at https://raw.githubusercontent.com/pietermonsieurs/ext_ITM_FA5/refs/heads/master/metadata_schisto.txt
cd ~/microbiome_training/data/
wget https://raw.githubusercontent.com/pietermonsieurs/ext_ITM_FA5/refs/heads/master/metadata_schisto.txt
wget https://github.com/pietermonsieurs/ext_ITM_FA5/raw/refs/heads/master/manifest.txt

## inspect the text file with less and cat
less metadata_schisto.txt
cat metadata_schisto.txt

## move the metadata file to the data directory
mv metadata_schisto.txt data/


## download the fastq files from the github repository 
## https://github.com/pietermonsieurs/ext_ITM_FA5/raw/refs/heads/master/course_material/fastq_data.tar
wget https://github.com/pietermonsieurs/ext_ITM_FA5/raw/refs/heads/master/course_material/fastq_data.tar
tar -xvf fastq_data.tar

## check the file size of one of the fastq files (LEM0.03_1.fastq.gz), unzip this fastq file, inspect the long list and 
## inspect the fastq file with less, count the number of lines in the fastq file, then gzip it again
du -sh LEM0.03_1.fastq.gz
gunzip LEM0.03_1.fastq.gz
ll 
less LEM0.03_1.fastq
gzip LEM0.03_1.fastq

## check the disk usage of all fastq file in the directory using the wild character *
## do the same for only the Read1 file (ending with _1.fastq.gz)
du -sh *
du -sh *_1.fastq.gz


## take an overview of all the files in your directory using the tree command
cd ~/microbiome_training
tree





