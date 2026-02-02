import matplotlib.pyplot as plt
import numpy as np
import matplotlib.patches as matpatch
from matplotlib.patches import Rectangle
import sys

infile = sys.argv[1]
name = sys.argv[2]

def read_hapcut(hapcut_results):
    blocks = []
    current_block = [] # a bit less confusing with this name, just blocks was ...suboptimal


    with open(hapcut_results, "r") as file:
        for line in file:
            if line.startswith('BLOCK'):
                if current_block:
                    blocks.append(current_block)
                    current_block = [] # reset, so this temporary list is ready to use again
            elif line.startswith('********') or line.strip() == '':
                continue
            else:
                elements = line.strip().split()
                if len(elements) >= 12:
                    temp = {
                        'haplotype_a': elements[1],
                        'haplotype_b': elements[2],
                        'position': int(elements[4]),# who doesnt like a nice typecast
                        'ref_allele': elements[5],
                        'var_allele': elements[6]
                    }
                    current_block.append(temp)
    return blocks


def plot(all_blocks, outname):
    figure, ax = plt.subplots(figsize=(12,6))

    # set up the colors for all combinations i might find, if something else is there, something along the way went wrong...
    colorcodes = {
        ('0', '1'): '#48bbd8',# some cobalt blue
        ('1', '0'): '#ff8559',# coral is always nice
        ('0', '0'): '#3a5a40',
        ('1', '1'): '#9c27b0',
        ('-', '-'): '#cccccc'
    }

    y_position = 0
    # list comprehension, i slowly get the hang of it...
    num_vars = max(len(block) for block in all_blocks) if all_blocks else 0

    for block_index, block in enumerate(all_blocks):
        for variant_index, variant in enumerate(block):
            hapa = variant['haplotype_a']
            hapb = variant['haplotype_b']

            # now match the color
            color = colorcodes.get((hapa, hapb), '#cccccc')

            rectangle_a = Rectangle((variant_index, y_position), 1, 0.4, facecolor=color, edgecolor='black', linewidth=0.5)
            ax.add_patch(rectangle_a)
            # add the text --> also dynamically assign textcolor
            ax.text(variant_index + 0.5, y_position + 0.2, hapa, ha='center', va='center', fontsize=9, fontweight='bold', color='white' if hapa == '1' else 'black')

            rectangle_b = Rectangle((variant_index, y_position + 0.4), 1, 0.4, facecolor=color, edgecolor='black', linewidth=0.5)
            ax.add_patch(rectangle_b)
            # same story here as with haplotype a
            ax.text(variant_index + 0.5, y_position + 0.6, hapb, ha='center', va='center', fontsize=9, fontweight='bold', color='white' if hapb == '1' else 'black')
        # a little label for each block--> this way each variant and each block have their own label, i just hope this wont end up super crowded
        ax.text(-0.5, y_position + 0.4, f'Block {block_index +1}', ha='right', va='center', fontsize=10, fontweight='bold')

        if block_index < len(all_blocks) -1:
            ax.axhline(y=y_position + 0.9, color='gray', linestyle='--', alpha=0.5)
        y_position += 1 # increase the counter were going from left to right

    ax.set_xlim(-1, num_vars)
    ax.set_ylim(-0.1, y_position)
    ax.set_xlabel('variant index', fontsize=12)
    ax.set_ylabel('phasing blocks', fontsize=12)
    ax.set_title('haplotype phasing', fontsize=14, fontweight='bold')

    # no ticks please
    ax.set_yticks([])

    # now the legend: this is quite important here as many things are color coded..
    legend = [
        matpatch.Patch(color='#48bbd8', label='0|1'),
        matpatch.Patch(color='#ff8559', label='1|0'),
        matpatch.Patch(color='#3a5a40', label='0|0'),
        matpatch.Patch(color='#9c27b0', label='1|1'),
        matpatch.Patch(color='#cccccc', label='Unphased')
    ]
    ax.legend(handles=legend, loc='upper right')

    # finally add the A and B text assignments to the haplotypes
    ax.text(0.02, 0.98, 'A', transform= ax.transAxes, fontsize=12, fontweight='bold', va='top', bbox=dict(boxstyle="round,pad=0.3", facecolor = '#48bbd8'))
    ax.text(0.02, 0.85, 'B', transform= ax.transAxes, fontsize=12, fontweight='bold', va='top', bbox=dict(boxstyle="round,pad=0.3", facecolor = '#ff8559'))

    plt.tight_layout()
    return figure
    plt.savefig(f'haplotype_plot_{outname}.png')



temp = read_hapcut(infile)
picture = plot(temp, name)
picture.savefig(f'haplotype_plot_{name}.png')