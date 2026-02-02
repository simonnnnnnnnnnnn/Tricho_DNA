import pandas as pd
import matplotlib.pyplot as plt
from pycircos import CircosPlot
import sys


incoming_vcf = sys.argv[1]
index = sys.argv[2]
name = sys.argv[3]


variant_frame = pd.read_csv(incoming_vcf, comment='#', sep='\t', header = 0)

# info filed has a lot of info --> needs to be extracted. so this funcitons reads it and makes a dict out of it
def get_info(info):
    info_dict = {}
    field = info.split(';')
    for element in field:
        if '=' in element:
            key, val = element.split('=', 1)
            info_dict[key] = val
    return info_dict

# apply function, R vibes included
variant_frame['info_dict'] = variant_frame['INFO'].apply(get_info)

# get the contog lenghts --> bows / arches in the circos plot
contig_lens = pd.read_csv(index, sep='\t', header=None, usecols=[0,1], names=['contig', 'len'])

# now the circosplot
circos = CircosPlot()

for sth, row in contig_lens.iterrows():
    contig_name = row['contig']
    contig_len = row['len']
    circos.add_chromosome(contig_name, contig_len)# so every contig becomes a part of the plot --> width determined by len

# Now the snps
for s, variant in variant_frame.iterrows():
    con = variant['CHROM']
    pos = int(variant['POS'])
    circos.add_track(con, pos, pos+1, color='red')

# finish
circos.draw()
finalname = f"circos_plot_{name}.png"
circos.savefig(finalname)