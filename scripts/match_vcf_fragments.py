import pandas as pd
import sys
import re

info = sys.argv[1]
path = sys.argv[2]
mixed_files = sys.argv[3:]

fragmentfiles = []
vcffiles = []

# sort files into bam and vcf
for i in range(len(mixed_files)):
    if ".vcf" in mixed_files[i]:
        vcffiles.append(mixed_files[i])
    elif ".fragments" in mixed_files[i]:
        fragmentfiles.append(mixed_files[i])
    else:
        print("wrong file in list")

csvfile = pd.read_csv(info, sep=",", header=0)

def match(array, pattern):
    for element in array:
        if re.search(pattern, element):
            res = element
            break # thats not elegant, there should only ever be one element fitting the pattern, but just to be safe
    return res

# make lists to save the bams and vcfs in order
temp_fragment = []
temp_vcf = []

# match bam and vcf to patterns (the names in csv file)
for names in csvfile['name']:
    fragment = f'{path}/results/haplotyping/{match(fragmentfiles, names)}' # match names to the file in bamfiles
    vcf = f'{path}/results/bcftools/{match(vcffiles, names)}' # same story as above
    temp_fragment.append(fragment)
    temp_vcf.append(vcf)


# make a df from the match bams and vcfs
outdict = {'vcf':temp_vcf, 'fragment': temp_fragment}

outframe = pd.DataFrame(outdict)

outframe.to_csv("vcf2fragment.csv", header=True, index=False)