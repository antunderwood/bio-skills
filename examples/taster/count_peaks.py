"""Count BED peaks overlapping each gene in a GTF file (any overlap of at least 1 base, strand ignored).

Usage: python count_peaks.py genes.gtf peaks.bed > counts.tsv
"""
import sys


def read_genes(path):
    genes = []
    with open(path) as fh:
        for line in fh:
            if line.startswith("#") or not line.strip():
                continue
            chrom, _, feature, start, end, _, _, _, attrs = line.rstrip("\n").split("\t")
            if feature != "gene":
                continue
            gene_id = attrs.split('gene_id "')[1].split('"')[0]
            genes.append((gene_id, chrom, int(start), int(end)))
    return genes


def read_peaks(path):
    with open(path) as fh:
        return [(f[0], int(f[1]), int(f[2])) for f in (line.split("\t") for line in fh if line.strip())]


def count(genes, peaks):
    counts = {}
    for gene_id, chrom, start, end in genes:
        counts[gene_id] = sum(
            1 for p_chrom, p_start, p_end in peaks
            if p_chrom == chrom and p_start < end and p_end > start
        )
    return counts


if __name__ == "__main__":
    counts = count(read_genes(sys.argv[1]), read_peaks(sys.argv[2]))
    print("gene_id\tn_peaks")
    for gene_id, n in counts.items():
        print(f"{gene_id}\t{n}")
