#let title = "Automated Discovery of Simple Bit Manipulation Instructions Using Superoptimizers"
#let cover-title = (
  "Automated Discovery of Simple Bit",
  "Manipulation Instructions",
  "Using Superoptimizers",
)
#let author = "Mitch Briles"
#let degree = "Bachelor of Science"
#let major = "Computer Science"
#let supervisor = "John Regehr"
#let school-director = "Sneha Kumar Kasera"
#let dugs = "Daniel Kopta"
#let date = "November 2026"
#let year = "2026"

#set document(title: title, author: author)

#let double-space = 1.32em
#let single-space = 0.65em

#set page(paper: "us-letter", margin: (left: 1.5in, rest: 1in), numbering: none)
#set text(font: "Liberation Serif", size: 12pt, lang: "en")
#set par(
  justify: true,
  leading: double-space,
  spacing: double-space,
  first-line-indent: 0.5in,
)

#show math.equation: set text(font: "New Computer Modern Math")
#show math.equation.where(block: true): set block(above: double-space, below: double-space)
#set math.mat(delim: "[", row-gap: 0.4em, column-gap: 0.9em)
#set math.vec(delim: "[", gap: 0.4em)

#let nbit = box[$n$-bit]

#show raw: set text(font: "DejaVu Sans Mono", size: 0.85em)
#show raw.where(block: true): set par(leading: single-space)
#show raw.where(block: true): block.with(inset: (left: 0.5in), above: 24pt, below: 24pt)

#show figure.caption: set par(leading: single-space, justify: true)
#show figure.caption: set align(left)
#show figure: set block(above: 2 * double-space, below: 2 * double-space)

#let bit-on = rgb("#1f3a8a")
#let bit-off = rgb("#e4e8ee")

#let bit-matrix(m, size) = {
  let n = m.len()
  let cell = size / n
  let gap = cell * 0.12
  box(width: size, height: size, fill: bit-off, {
    for (r, row) in m.enumerate() {
      for (c, v) in row.enumerate() {
        if v == 1 {
          place(dx: c * cell, dy: r * cell, rect(width: cell, height: cell, fill: bit-on, stroke: none))
        }
      }
    }
    for k in range(1, n) {
      let w = if calc.rem(k, 8) == 0 { 2.5 * gap } else { gap }
      place(dx: k * cell - w / 2, rect(width: w, height: size, fill: white, stroke: none))
      place(dy: k * cell - w / 2, rect(width: size, height: w, fill: white, stroke: none))
    }
  })
}

#let matrix-panel(m, label, size: 2.35in, row-title: true) = {
  let n = m.len()
  set text(size: 8pt)
  set par(leading: single-space, first-line-indent: 0pt, justify: false)
  grid(
    columns: (auto, auto, size),
    rows: (auto, auto, size, auto),
    column-gutter: 3pt,
    row-gutter: 3pt,
    [], [], align(center)[input bit],
    [], [], box(width: size)[#str(n - 1) #h(1fr) 0],
    if row-title { align(horizon, rotate(-90deg, reflow: true)[output bit]) } else { [] },
    align(right, box(height: size)[#str(n - 1) #v(1fr) 0]),
    bit-matrix(m, size),
    [], [], align(center, pad(top: 4pt, text(size: 10pt, label))),
  )
}

#let swatch(fill) = box(baseline: 1pt, rect(width: 7pt, height: 7pt, fill: fill, stroke: none))

#let text-primary = rgb("#191919")
#let text-secondary = rgb("#666666")
#let isa-colors = (rgb("#257de0"), rgb("#f47230"), rgb("#00b894"))

#let savings-chart(data, max: 12, step: 2, label-width: 1.7in, plot-width: 3.3in) = {
  let bar-h = 9pt
  let bar-gap = 2pt
  let group-gap = 16pt
  let group-h = 3 * bar-h + 2 * bar-gap
  let plot-h = data.rows.len() * group-h + (data.rows.len() - 1) * group-gap
  let x0 = label-width + 10pt
  let x(v) = plot-width * v / max
  let fmt(v) = [#calc.round(100 * v, digits: 1)%]
  set text(size: 8pt, fill: text-primary)
  set par(leading: single-space, spacing: single-space, first-line-indent: 0pt, justify: false)
  stack(
    spacing: 10pt,
    align(center, {
      for (k, isa) in data.isas.enumerate() {
        swatch(isa-colors.at(k))
        h(3pt)
        isa
        if k < data.isas.len() - 1 { h(1.4em) }
      }
    }),
    box(width: x0 + plot-width + 0.9in, height: plot-h + 30pt, {
      for t in range(0, max + 1, step: step) {
        place(dx: x0 + plot-width * t / max, line(
          length: plot-h,
          angle: 90deg,
          stroke: 0.5pt + if t == 0 { text-secondary } else { rgb("#e6e6e6") },
        ))
        place(dx: x0 + plot-width * t / max - 10pt, dy: plot-h + 4pt, box(
          width: 20pt,
          align(center, text(fill: text-secondary)[#t]),
        ))
      }
      place(dx: x0, dy: plot-h + 18pt, box(
        width: plot-width,
        align(center, text(fill: text-secondary)[Executed instructions saved (%)]),
      ))
      for (g, row) in data.rows.enumerate() {
        let y0 = g * (group-h + group-gap)
        place(dy: y0, box(width: label-width, height: group-h, align(right + horizon, [
          #text(size: 9pt, eval(row.name, mode: "markup")) \
          #text(fill: text-secondary, row.program)
        ])))
        for (k, v) in row.share.enumerate() {
          let y = y0 + k * (bar-h + bar-gap)
          if v > 0 {
            place(dx: x0, dy: y, rect(
              width: x(100 * v),
              height: bar-h,
              fill: isa-colors.at(k),
              stroke: none,
            ))
          }
          place(dx: x0 + x(100 * v) + 3pt, dy: y, box(height: bar-h, align(horizon, fmt(v))))
        }
      }
    }),
  )
}

#set heading(numbering: "1.1")
#show heading.where(level: 1): set heading(supplement: [Chapter])
#show heading: set text(size: 12pt, weight: "regular")

#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  set align(center)
  block(above: 0pt, below: 2 * double-space, sticky: true, {
    if it.numbering != none {
      [CHAPTER #counter(heading).display("1")]
      linebreak()
    }
    upper(it.body)
  })
}

#show heading.where(level: 2): it => block(
  above: 1.5 * double-space,
  below: double-space,
  sticky: true,
  {
    set text(style: "italic")
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(0.75em)
    }
    it.body
  },
)

#show outline.entry.where(level: 1): it => link(
  it.element.location(),
  it.indented(it.prefix(), [#upper(it.body()) #box(width: 1fr, it.fill) #it.page()]),
)

#let signature(name, role) = stack(
  spacing: 0.6em,
  line(length: 2.6in, stroke: 0.5pt),
  name,
  role,
)

#page(numbering: none)[
  #set align(center)
  #set par(justify: false, leading: single-space, spacing: single-space, first-line-indent: 0pt)

  #v(0.25in)
  #upper(cover-title.join(linebreak()))

  #v(2.5em)
  by
  #v(1.2em)
  #author

  #v(3em)
  A Senior Thesis Submitted to the Faculty of \
  The University of Utah \
  In Partial Fulfillment of the Requirements for the

  #v(1.2em)
  Degree of #degree

  #v(2.5em)
  In
  #v(1.2em)
  #major

  #v(3em)
  #align(left)[Approved:]
  #v(3.5em)
  #align(left, grid(
    columns: (1fr, 1fr),
    column-gutter: 2em,
    row-gutter: 4.5em,
    signature(supervisor, "Thesis Faculty Supervisor"),
    signature(school-director, "Director, Kahlert School of Computing"),
    signature(dugs, "Director of Undergraduate Studies"),
  ))

  #v(1fr)
  #date
  #v(2em)
  Copyright © #year #author \
  All Rights Reserved
]

#set page(numbering: "i", number-align: center + bottom)

#heading(numbering: none)[Abstract]

Specialized hardware for AI, cryptography, and other computation requires
instruction sets specialized for the specific use case. Chip designers have the
task of providing an instruction set architecture (ISA) that is manageable and
meets performance needs. A new instruction should meet three criteria: (1) it
should fill a gap in the existing ISA, (2) it should be sufficiently common
to warrant reservation in encoding space, and (3) the size and complexity of the
circuit and thus die area should be justified by the gains. This paper uses
superoptimization to discover a class of bit manipulation instructions that can
be expressed as operations in certain bit-matrix algebras. We automatically express sequences of
instructions as field/semiring operations, then determine which operations are most
common. We learned that for these particular kinds of operations, chip designers have done a
good job of providing hardware support for a wide variety of use cases. We found
very few examples that fit all of the above criteria, and it is our opinion that
this is not a particularly effective technique for discovering instruction
candidates.

#outline(title: [Table of Contents], indent: auto)

#set page(numbering: "1", number-align: right + top)
#counter(page).update(1)

= Introduction

== Algebras of Interest <sec:abm>

If we imagine an #nbit integer as a vector of bits, we can express some
operations as multiplication by a constant $n times n$ bit matrix. For example,
consider the 4-bit pattern for the number 13: `1101`. An arithmetic right shift
by 1 results in `1110`. We can instead write this operation as follows:

$
  mat(
    1, 0, 0, 0;
    1, 0, 0, 0;
    0, 1, 0, 0;
    0, 0, 1, 0;
  )
  vec(1, 1, 0, 1)
  =
  vec(1, 1, 1, 0)
$

Note that this matrix performs the unary operation "arithmetic shift right by 1."
Let's say that, for some reason, we want the least significant bit (LSB) to always be set to `1`.
Notice that it's impossible to pick a matrix that will guarantee an output LSB of `1` for any bit vector input.
We need to introduce a mask:

$
  mat(
    1, 0, 0, 0;
    1, 0, 0, 0;
    0, 1, 0, 0;
    0, 0, 0, 0;
  )
  vec(x_3, x_2, x_1, x_0)
  +
  vec(0, 0, 0, 1)
  =
  vec(x_3, x_3, x_2, 1)
$

To guarantee that the LSB is always set, two things changed. First, we cleared the
bottom row of the matrix to ensure the intermediate LSB is zero. Then we
introduced another #nbit value that acts as a mask.

To be more precise, the elements of these matrices belong to
GF$(2)$, the finite field with two elements. In this field, addition is equivalent to logical XOR,
and multiplication is equivalent to logical AND. The above example happens to work
the same for both ordinary matrix algebra and GF$(2)$, but this is not always the case.
This kind of operation can be used to create any permutation of the input bits, clear
and set arbitrary bits, and perform other operations such as broadcasting a bit.

A useful property of these affine operations is the way they compose. Suppose
we have some operation on a value $x$ that can be represented as
$y = M_1 x xor b_1$, and some operation on the result, $z = M_2 y xor b_2$. Then we
can write

$
  z = M_2 (M_1 x xor b_1) xor b_2 = (M_2 M_1) x xor (M_2 b_1 xor b_2).
$

If $M_1$, $M_2$, $b_1$, and $b_2$ represent concrete operations known at compile
time, we can precompute $M_2 M_1$ and $M_2 b_1 xor b_2$.

What if we want to do something like set all bits if any bits are set? With this
affine transformation, we can't. #text(red)[Include short proof or Z3 output?]
This points to a sizeable class of operations that cannot be written this way.
To get around this, we introduce other, similar operations. For example, instead
of using XOR for addition (as with GF$(2)$), we can use OR. This is the Boolean
semiring $({0,1}, or, and)$. Whereas before we had (for 2-bit numbers)

#text(red)[For these matrices, I currently have the subscript numbers matching standard
bitvector numbering, which is much different from standard matrix indexing. Is that ok? ]
$
  mat(m_(1,1), m_(1,0); m_(0,1), m_(0,0)) vec(x_1, x_0) xor vec(b_1, b_0)
  =
  vec(
    (m_(1,1) and x_1) xor (m_(1,0) and x_0) xor b_1,
    (m_(0,1) and x_1) xor (m_(0,0) and x_0) xor b_0
  )
$

We now also define

$
  mat(m_(1,1), m_(1,0); m_(0,1), m_(0,0)) dot.o vec(x_1, x_0) or vec(b_1, b_0)
  =
  vec(
    (m_(1,1) and x_1) or (m_(1,0) and x_0) or b_1,
    (m_(0,1) and x_1) or (m_(0,0) and x_0) or b_0
  )
$

The new operation has a different algebraic structure. The operation is still
affine and thus closed under composition, but in the weaker, semiring sense.
To generalize this further, we may want to have the ability to specify different
operations for the intermediate sums of the matrix multiplication and the mask
(e.g., $M dot.o x plus.o b$). We call these operations `ABM.<acc>.<mask>`
(affine/arbitrary bit manipulation) where
`acc`, `mask` $in$  ${$`or`, `xor`, `and`$}$.  For our purposes, we are interested
in the following operations:
$
  #raw("ABM.xor.xor") & wide y_i=b_i xor xor.big_(j) (M_(i j) and x_j) \
  #raw("ABM.or.xor") & wide y_i=b_i xor or.big_(j) (M_(i j) and x_j) \
  #raw("ABM.or.or") & wide y_i=b_i or or.big_(j) (M_(i j) and x_j) \
  #raw("ABM.and.xor") & wide y_i=b_i xor and.big_(j) (M_(i j) and x_j) \
  #raw("ABM.and.and") & wide y_i=b_i and and.big_(j) (M_(i j) and x_j)
$

where $y_i$ is entry $i$ of the result.


== Existing Instructions

Certain unary operations can be represented as an affine transformation. Some
examples include bit reversal, sign/zero extension, and bitwise NOT. It is
important to note that a binary (two-argument) operation can be considered "unary"
at compile time if one of
the arguments is constant or otherwise known at compile time. For example, the left shift operation cannot be
represented this way in general, but a left shift by 3 can. With that in mind,
we can also represent arithmetic/logical right shift by a constant, bit rotation
by a constant, XOR with a constant, setting/clearing arbitrary bits, and
compositions thereof. Even more operations can be included if we consider known
bits. For example, if we perform a left shift by 2, we know the two least
significant bits of the result are zero. An addition of the constant 3 (binary
`11`) can then be understood as setting those two bits. The benefit of using
a superoptimizer is that we can find these non-trivial cases without having to
specify all ways in which operations can compose to `ABM`.

Some operations that are generally considered bit manipulation cannot be
represented by `ABM`. These include population count and
counting leading/trailing zero bits.

== Gaps in an ISA

Different maintainers have different criteria for what is considered a gap in
their ISA. The RISC-V BitManip task group @riscv-bitmanip requires that a new
instruction fulfill the purpose of three existing instructions, because patterns
of just two instructions can be fused into macro-ops by high-end processors. To
meet this criterion, we can consider matrices that replace three or more
instructions by carefully tuning Minotaur's cost model. This task group also
requires that instructions be simple and easy to implement in hardware. Because
of the nature of these transformations, they are very easily expressed as
circuits.

= Related Work

There has been substantial effort by architecture researchers to automate the
design of domain-specific hardware @giaquinta2015 @pozzi2006 @clark2005. Many of
these approaches are limited in that they require substantial manual work by
experts, or rely on "syntactic merging of similar patterns, but overlook
semantic equivalence for full reusability" @isamore. 

== E-graphs

ISAMORE @isamore, which
also searches for patterns in LLVM IR, uses a more sophisticated
e-graph-based algorithm @egg that reasons about semantic equivalence.

An e-graph algorithm is powerful, but cannot typically reason about semantic _refinement_.
So if the semantics of some LLVM IR do not specify some bit of a value, Minotaur
can pick a value that is advantageous for an optimization. Because of this, our
approach can find rewrites that an e-graph approach cannot.

== Bit-matrix Instructions in Hardware

One of the original inspirations for this paper was Intel's `GF2P8AFFINEQB`
(Galois Field Affine Transformation) instruction @intel-sdm, which multiplies each byte of a vector register by an
$8 times 8$ bit matrix and XORs in an 8-bit constant.

Another interesting example is the `BMM.64` instruction on Cray supercomputers
@lee1992bmm @cray-cal-x1 @hilewitz2008.
This performs matrix multiplication of two $64 times 64$
bit matrices. An instruction like this continues to be impractical to support in
hardware for most systems because the number of register bits needed is huge.

To be clear, the goal of this paper is not to suggest more such instructions should
be added to modern ISAs. Instead, we find specific matrices that _would_ appear
often, then suggest the logic encoded in any particular matrix can be expressed
simply in circuits. 


= Methods

Our method leverages some existing tools. Alive2 @alive2 can check that
one LLVM IR instruction sequence refines another, which lets us prove that a
region is equivalent to an `ABM` call. Minotaur @minotaur extracts small
sequences of LLVM IR, enumerates
candidate rewrites for them, and uses Alive2 to synthesize any constants
and verify that a candidate is a refinement of the original. A candidate is
kept only if it is also cheaper according to Minotaur's cost model.
To make this work, these tools needed some modifications. 

== Define Semantics of `ABM.<acc>.<mask>` in Alive2

This is implemented as
a special case for a call to a function named `ABM` ("affine/arbitrary bit
manipulation"). Here is an example function declaration in LLVM IR:

```
declare i8 @ABM.xor.xor(i8, i64, i8)
```

The first argument is an #nbit vector $x$. The second argument is the
$n times n$ ($n^2$-bit) matrix $M$. The third argument is the #nbit mask $b$.
The SMT encodings specified in Alive2 follow the definitions given in @sec:abm.

== Patch Minotaur to Use the Instructions

First, we patched Minotaur's enumerator to always consider `ABM` and to synthesize constants for the matrix and mask.

Next, we ensured Minotaur does not see it as profitable to replace just
one instruction with `ABM`. The cost model only keeps rewrites that replace at
least two instructions, and the ranking below looks for those that replace three or more.

While working with Minotaur, one can quickly run into performance problems. The
search space of LLVM IR programs is incredibly large, and the difficulty of Alive2
queries can easily explode with increased cut size, so we had to make some
optimizations to avoid having to run the search for multiple weeks straight. 

== Gather Data on Common Transformations

We kept track of each transformation that Minotaur considered (along with
the instructions it replaced, to preserve the original intent of the program)
and ranked them across all programs based on how common they are. We then looked
through the most popular operations and matched them with
the original program intent to determine whether any could be candidates for
new bit manipulation instructions.

The ranking is done by a Python script that reads Minotaur's logs. Each
entry in the log is a region that was proved equivalent to a single `ABM` call.
It keeps track of its matrix and mask, its input and output widths, the instructions it
replaced, its source location and how many
times it executed. The script groups entries by algebra, input widths, matrix, and
mask. Two regions are regarded as the same candidate if they compute exactly the same
function. For each candidate it counts the number of static occurrences and
the number of distinct projects in which it appears. It then estimates the operation's
cost (simply number of instructions, for our purposes) on #box("x86-64"), AArch64 and #box("RISC-V").

When run on a large corpus, the script makes two passes. The first writes a list
of every candidate that saves at least one instruction somewhere and occurs in at
least two projects. Each region in the list is then compiled with `llc` for the three targets.
The second pass ranks the candidates using these criteria, in order of importance:

+ *Static saving.* A candidate is ranked highly only if it saves at least two instructions on
  every ISA. We also relaxed this condition so that we could see operations that
  saved on _at least one_ ISA.
+ *Ubiquity.* Candidates are ordered by the number of distinct projects
  they appear in.
+ *Dynamic savings.* For profiled programs, a separate table orders candidates by the
  number of programs in which they would save at least 0.1% of executed
  instructions.
+ *Best known case.* Ties are then broken by the largest percentage of executed instructions saved in any
  single program.
With the ranking system done, we just need a large number of programs to process.

A good collection of optimized LLVM IR is in the `llvm-opt-benchmark` repository.
The tool was given all 240 programs composed of nearly 3.5 million functions for a total of
277,387,346 LLVM IR instructions. Minotaur was given a 45-second limit per function,
which the keen reader may notice gives a worst-case run time of almost 5 years.
In practice, no function will exceed a few milliseconds since the modified
Minotaur is designed to prioritize `ABM`, and early return in many cases. Furthermore,
both Minotaur and Alive2 have built-in cache systems, and we ran the tool on a machine
with 64 threads. With all of these time saves, we can get the total run time down
to just a few hours.


= Results

Recall that we hope to see operations that occur frequently (preferably on hot paths) and that are
implemented by a significant number of machine instructions. It is also preferred
if the operation is found to be frequent in at least two codebases.

The expectation was that there would be several such operations, but in practice
we found just two genuinely good candidates, Mersenne Twister tempering and ZigZag
coding, with some honorable mentions. We also include the SHA-2 functions, which
RISC-V already supports, but compilers don't currently take advantage of them.

== Mersenne Twister

#let mt = json("figures/mt_temper.json")

#figure(
  stack(
    spacing: 12pt,
    grid(
      columns: 2,
      column-gutter: 0.35in,
      matrix-panel(mt.temper, [(a) `temper`, $32 times 32$]),
      matrix-panel(mt.temper64, [(b) `temper64`, $64 times 64$]),
    ),
    text(size: 9pt)[#swatch(bit-on) #h(2pt) 1 #h(1.2em) #swatch(bit-off) #h(2pt) 0],
  ),
  kind: image,
  caption: [The matrices of the Mersenne Twister tempering functions.
    Rows are output bits and columns are input bits. A dark cell in row $i$ and
    column $j$ means that input bit $j$ is XORed into output bit $i$.],
) <fig:mt-temper>

The Mersenne Twister @matsumoto1998 is the default pseudo-random number
generator in Python, PHP, Ruby, R, legacy NumPy, and it is often used in C++ via
`std::mt19937`.

One of the common matrices we found is the generator's _tempering_ matrix.
Before the generator outputs a word, it performs some bit-twiddling shifts, masks,
and XORs on the word.
Interestingly, the authors of the original Mersenne Twister paper, Matsumoto and
Nishimura, also write about tempering in terms of matrices. They call $T$ the
"tempering matrix" @matsumoto1998. In our notation, tempering is a single `ABM.xor.xor` operation
with $M = T$ and $b = 0$. @fig:mt-temper shows the tempering matrices of
`std::mt19937` and `std::mt19937_64`. It's fun to imagine how the stripes
arise from the shifting and masking.


== ZigZag Encode and Decode

#let zz = json("figures/zigzag.json")

#figure(
  stack(
    spacing: 12pt,
    grid(
      columns: 2,
      column-gutter: 0.35in,
      matrix-panel(zz.encode, [(a) encode, $32 times 32$], size: 1.85in),
      matrix-panel(zz.decode, [(b) decode, $32 times 32$], size: 1.85in, row-title: false),
    ),
    text(size: 9pt)[#swatch(bit-on) #h(2pt) 1 #h(1.2em) #swatch(bit-off) #h(2pt) 0],
  ),
  kind: image,
  caption: [The matrices of 32-bit ZigZag encoding and decoding.],
) <fig:zigzag>

ZigZag encoding maps signed to unsigned integers like so: $
0, -1, 1, -2, 2, ... arrow 0, 1, 2, 3, 4, ...
$
An example use case is Protocol Buffers (Protobuf) @protobuf-encoding, which stores smaller integers
in fewer bytes. A $-1$ in two's complement is all ones, but after ZigZag maps $-1->1$
it can be stored in just one byte. Encoding a signed 32-bit integer $x$ is
#box[`(x << 1) ^ (x >> 31)`], and decoding an unsigned one is
#box[`(x >> 1) ^ -(x & 1)`]. Each is a single `ABM.xor.xor` operation with $b = 0$.
We found the encode in 25 projects and the decode in 18. @fig:zigzag shows both matrices. The
diagonal stripe is the one-bit shift, and the full column is the bit that gets
XORed into every output bit: the sign bit when encoding, and the lowest bit when
decoding.


== SHA-2

#let sha = json("figures/sha256.json")

#figure(
  stack(
    spacing: 12pt,
    grid(
      columns: 4,
      column-gutter: 0.1in,
      matrix-panel(sha.Sigma0, [(a) $Sigma_0$], size: 1.15in),
      matrix-panel(sha.Sigma1, [(b) $Sigma_1$], size: 1.15in, row-title: false),
      matrix-panel(sha.sigma0, [(c) $sigma_0$], size: 1.15in, row-title: false),
      matrix-panel(sha.sigma1, [(d) $sigma_1$], size: 1.15in, row-title: false),
    ),
    text(size: 9pt)[#swatch(bit-on) #h(2pt) 1 #h(1.2em) #swatch(bit-off) #h(2pt) 0],
  ),
  kind: image,
  caption: [The matrices of the four SHA-256 functions.],
) <fig:sha256>

The SHA-2 functions are very common. We found the SHA-256 functions in 14
projects and the SHA-512 functions in 10. RISC-V already has an
instruction for each of them in the Zknh extension @riscv-crypto, but LLVM doesn't
have instruction selection for them, so they can only be emitted from built-ins.
AArch64 already computes each in just three instructions. x86-64 and AArch64 also
have SHA-256 extensions, but their instructions do full rounds in vector
registers as opposed to the individual functions. SHA-256 and SHA-512 @fips180-4 each use four functions,
$Sigma_0$, $Sigma_1$, $sigma_0$, and $sigma_1$, that XOR together three
rotations (or two rotations and a shift). For example, SHA-256
defines $
Sigma_0 (x) = op("rotr")(x, 2) xor op("rotr")(x, 13) xor op("rotr")(x, 22)
$
Each of the eight functions is a single `ABM.xor.xor` operation with $b = 0$,
and each takes five instructions on x86-64. @fig:sha256 shows the matrices of
the four SHA-256 functions. Each rotation is a diagonal that wraps around the
corner of the matrix.

== Instruction Savings

@fig:savings compares the three functions across the three ISAs. We consider
the program that would benefit most from having the operation(s) as a single instruction,
then determine what percentage fewer instructions would be executed at run time.
As noted in the figure, the numbers for the SHA-256 functions are especially large
because we combine the results for the whole group of instructions. It's also
notable that the ZigZag encode and decode functions don't typically appear
together. @tab:summary also lists occurrences and the number of instructions in
the minimal implementation per target.

#figure(
  savings-chart(json("figures/savings.json"), max: 40, step: 10),
  kind: image,
  caption: [Percentage of executed machine instructions that would be saved if
    the operation were a single instruction. We only include the programs with
    the most gains for each. The SHA-256 bars count all
    four functions together.],
) <fig:savings>

#figure(
  {
    set text(size: 9pt)
    set par(leading: single-space, first-line-indent: 0pt, justify: false)
    let group(body) = table.cell(colspan: 9, align: left, inset: (top: 7pt, bottom: 3pt), emph(body))
    let span4(body) = table.cell(colspan: 4, body)
    table(
      columns: (1.25in, ..(1fr,) * 8),
      align: (left, ..(center,) * 8),
      stroke: none,
      inset: (x: 3pt, y: 3.5pt),
      table.hline(stroke: 0.8pt),
      table.header(
        [], table.cell(colspan: 2)[MT19937], table.cell(colspan: 2)[ZigZag], span4[SHA-256],
        [], [`temper`], [`temper64`], [encode], [decode], [$Sigma_0$], [$Sigma_1$], [$sigma_0$], [$sigma_1$],
      ),
      table.hline(stroke: 0.5pt),
      group[Occurrences (across 240 projects)],
      [Projects], [38], [9], [25], [18], [14], [14], [14], [14],
      [Sites], [274], [68], [458], [417], [274], [274], [133], [146],
      table.hline(stroke: 0.1pt),
      group[Minimal implementation (instructions)],
      [x86-64], [14], [17], [3], [5], [5], [5], [5], [5],
      [AArch64], [9], [13], [2], [2], [3], [3], [3], [3],
      [RISC-V (no Zknh)], [13], [18], [3], [4], [5], [5], [5], [5],
      table.hline(stroke: 0.1pt),
      group[Measured savings (% of executed instructions)],
      [Program], [gapbs], [--], [ALAC], [flac], span4[sha256sum (four functions combined)],
      [x86-64-v3], [20.3], [--], [0.8], [2.8], span4[31.9],
      [AArch64], [11.9], [--], [0.9], [1.1], span4[23.4],
      [RISC-V (no Zknh)], [16.1], [--], [0.9], [2.7], span4[37.3],
      table.hline(stroke: 0.1pt),
      group[Fixed circuit],
      [XOR gates], [122], [187], [31], [31], [64], [64], [61], [54],
      [Logic depth], [4], [3], [1], [1], [2], [2], [2], [2],
      table.hline(stroke: 0.8pt),
    )
  },
  kind: table,
  caption: [The candidate functions. A site is one
    place in the code that computes the function, so an unrolled loop counts
    once per copy. Gates are two-input XOR gates with no
    sharing between output bits.],
) <tab:summary>


= Conclusions

The results did not meet expectations. Almost all candidates either already
exist in one or more ISAs, are already implemented by very few instructions,
or have almost no benefit in real programs at run time. That being said, on top
of the actually good candidates, there are some honorable mentions. These are still potentially viable for some ISAs.

== Honorable Mentions

These are candidate instructions that narrowly miss our criteria. For example,
an instruction may be very common across domains and run on hot paths, but might
already have a one- or two-instruction implementation in both RISC-V and AArch64.
Our favorite honorable mentions are shown in @fig:honorable. @tab:honorable shows why these are rediscoveries.

#let hm = json("figures/honorable.json")
#let mention(m, label, body, first: false) = stack(
  spacing: 6pt,
  matrix-panel(m, label, size: 1.15in, row-title: first),
  block(width: 1.35in, {
    set text(size: 8.5pt)
    set par(leading: single-space, first-line-indent: 0pt, justify: false)
    body
  }),
)

#figure(
  stack(
    spacing: 12pt,
    grid(
      columns: 4,
      column-gutter: 0.12in,
      align: top,
      mention(hm.invmix, [(a) `ABM.xor.xor`], first: true)[*AES InvMixColumns.* Mixes the
        four bytes of a column during AES decryption @fips197.],
      mention(hm.orcb, [(b) `ABM.or.or`])[*OR-combine within bytes.* Sets each byte to
        `0xFF` if any of its bits is set, which finds zero bytes in fast
        `strlen`.],
      mention(hm.sm3p0, [(c) `ABM.xor.xor`])[*SM3 P0.* A permutation in the SM3 hash
        function @gbt32905, $x xor op("rotl")(x, 9) xor op("rotl")(x, 17)$.],
      mention(hm.bgr, [(d) `ABM.xor.xor`])[*BGR to ARGB.* Swaps the red and blue bytes of a
        pixel and sets the alpha byte to `0xFF`.],
    ),
    text(size: 9pt)[#swatch(bit-on) #h(2pt) 1 #h(1.2em) #swatch(bit-off) #h(2pt) 0],
  ),
  kind: image,
  caption: [The matrices of the honorable mentions.],
) <fig:honorable>

#figure(
  {
    set text(size: 9pt)
    set par(leading: single-space, first-line-indent: 0pt, justify: false)
    table(
      columns: (1.6in, ..(1fr,) * 6),
      align: (left, ..(center,) * 6),
      stroke: none,
      inset: (x: 3pt, y: 3.5pt),
      table.hline(stroke: 0.8pt),
      table.header(
        [], table.cell(colspan: 2)[x86-64], table.cell(colspan: 2)[AArch64], table.cell(colspan: 2)[RISC-V],
        [], [Count], [Instructions], [Count], [Instructions], [Count], [Instructions],
      ),
      table.hline(stroke: 0.5pt),
      [AES InvMixColumns], [3], [`movd`, `aesimc`, `movd`], [3], [`fmov`, `aesimc`, `fmov`], [1], [`aes64im`],
      [OR-combine within bytes], [11], [--], [8], [--], [1], [`orc.b`],
      [SM3 P0], [4], [--], [3], [`ror`, `eor`, `eor`], [1], [`sm3p0`],
      [BGR to ARGB], [4], [--], [4], [--], [2], [`xperm8`, `or`],
      table.hline(stroke: 0.8pt),
    )
  },
  kind: table,
  caption: [The fewest instructions known for each honorable mention on each
    ISA. The "Instructions" column lists the implementation when there are 3 or fewer.],
) <tab:honorable>

== Algebras Seen in Practice

@sec:abm defines five variations of `ABM`. We expected to see operations that
couldn't be expressed using `ABM.xor.xor` or `ABM.or.xor`. In practice, the extra
algebras didn't add much value. All of our main
candidates use `ABM.xor.xor`. Of the honorable mentions, only `orc.b` needs OR, and it appears in just one project.

The AND variations came close. There were 70 operations that can only be 
expressed with AND (for example `(x & m) == m`), save at least two instructions, and appear in at least five projects, but none of them
were hot in any profiled program.

So for finding fixed matrices, `ABM.xor.xor` is all we need. This also happens
to be the variation `GF2P8AFFINEQB` implements.

#set par(justify: false, first-line-indent: 0pt, leading: single-space, spacing: double-space)
#bibliography("refs.bib", title: [References], style: "association-for-computing-machinery")
