# Curtin University assignment and report template

This Quarto extension provides a Typst-based format for documents meeting Curtin University requirements for coursework assignments and research reports.

## Features

Document layouts
: This extension is optimized for Curtin University coursework assignments. Layouts for theses and research reports are included as reference templates in the `ref` directory.

Assignment headers
: Coursework documents include a standardized header table for unit details and student identifiers.

Marginal standards
: Assignment and report layouts apply 2.5cm margins. The thesis layout automatically uses a 4cm left margin for binding compliance.

Appendix and references
: The template manages alphanumeric appendix numbering and ensures the bibliography is positioned before appendices.

## Installation

To use this template in a new directory, run the following command:

```bash
quarto use template smilelab-dev/curtin-report
```

## Usage

Specify the document styles and author details in the YAML frontmatter of the .qmd file. Custom author fields belong in the metadata block for each author to ensure compatibility with the Quarto schema.

```yaml
---
title: "Assignment title"
doc-type: assignment
unit-code: "UNIT1000"
unit-name: "Unit name"
author:
  - name: "Author name"
    metadata:
      student-id: "12345678"
date: 2025-04-15
format:
  curtin-report-typst: default
---
```

## Metadata variables

### Document control

doc-type
: Defines the document layout. Options include "thesis", "report", and "assignment".

citation-style
: Sets the global style for both inline citations and the bibliography (e.g., "ieee", "apa", "chicago-author-date").

used-ai
: A list of AI tools and descriptions for the automated declaration section.

  Example:
  ```yaml
  used-ai:
    - ["ChatGPT", "Assisted with brainstorming the introduction."]
  ```

### Authorship

author.metadata.student-id
: The student identifier assigned to an author.

author.metadata.role
: The specific function performed by the author in a group project.

author.metadata.contribution-pc
: The percentage of the total work attributed to the author.

### Report and assignment fields

student-id
: A root-level field for the student identifier, used in single-author documents.

unit-code
: The alphanumeric code identifying the university unit.

unit-name
: The full title of the university unit.

instructor
: The name of the academic staff member overseeing the project.

report-label
: An optional text label appearing on the report title page (e.g., "LAB REPORT").

subtitle
: A secondary title appearing on the report title page.

### Thesis fields

enrolling-area
: The school or department responsible for the student's enrollment.

degree
: The specific title of the degree being pursued.

orcid
: The digital identifier for the researcher.

human-ethics-approval
: The approval number assigned by the human research ethics committee.

animal-ethics-approval
: The approval number assigned by the animal ethics committee.

declaration-date
: An override for the signature date on the declaration page if it differs from the submission date.

## Requirements

- Quarto version 1.9.36 or higher.
- Standard academic fonts. Times New Roman is recommended for compliance with Curtin University standards.

## License

This project is licensed under the CC0 1.0 Universal license.