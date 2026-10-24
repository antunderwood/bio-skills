# GLOSSARY

Project glossary. Agents and humans use these words with exactly these meanings. When a term is ambiguous in conversation, resolve it here first; add new terms as they are agreed (`bio-grill` and `bio-explore` maintain this file).

## Project

- **Project goal:** _one sentence_
- **Organism / assembly / annotation:** _see .bio-skills.yaml_

## Samples and sequencing

| Term | Meaning in this project | Not to be confused with |
| --- | --- | --- |
| Subject | The individual organism or donor | Sample |
| Sample | A biological specimen taken from a subject at one time and site | Library |
| Library | One prepared sequencing library from a sample | Run, lane |
| Run | One sequencing instrument run | Lane |
| Lane / flowcell | Physical unit of a run | Library |
| Read | One sequenced string from one end of a fragment | Fragment, template |
| Fragment (template) | The DNA/RNA molecule; a read pair comes from one fragment | Read |
| Replicate (biological) | Independent samples under one condition | Technical replicate |
| Replicate (technical) | Repeated measurement of one sample | Biological replicate |

## Coordinates and genomics

| Term | Meaning in this project | Not to be confused with |
| --- | --- | --- |
| Position | 1-based, closed, unless the type says otherwise | 0-based offset |
| Interval | Our `Interval` type: explicit `start`, `end`, `convention` | Raw tuples |
| Depth | Reads covering one base | Coverage |
| Coverage | Fraction of target bases at or above a depth threshold | Depth |
| Gene | Annotation gene ID (stable ID with version) | Transcript, gene symbol |
| Transcript | Annotation transcript ID | Gene |
| Variant | A difference from the reference at a locus | Allele, genotype |
| Allele | One version of a locus (REF or one ALT) | Variant |
| Genotype | Alleles carried by one sample at one locus | Variant |

## Analysis

| Term | Meaning in this project | Not to be confused with |
| --- | --- | --- |
| Count | Raw integer reads assigned to a feature | Normalised expression |
| Normalised expression | _state method, e.g. size-factor normalised counts_ | Count, TPM |
| Significant | _state test, correction and threshold, e.g. BH adjusted p < 0.05_ | Nominal p < 0.05 |
