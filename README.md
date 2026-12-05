# Containers-RTree

[![CI](https://github.com/pharo-containers/Containers-RTree/actions/workflows/CI.yml/badge.svg)](https://github.com/pharo-containers/Containers-RTree/actions/workflows/CI.yml)
![Pharo](https://img.shields.io/badge/Pharo-13%20%7C%2014%20%7C%2015-blue)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

An R-tree: a collection of objects, each with a rectangle, that answers quickly which
objects lie at a point or touch a rectangle. Typical uses are picking the shape under
the mouse in a large drawing, and drawing only the shapes in the visible area.

This implementation is based on the R-tree of [Roassal](https://github.com/pharo-graphics/Roassal)
([pharo-graphics/RTree](https://github.com/pharo-graphics/RTree), `RTreeCollection`), extracted
as a standalone container so that it can be used by Roassal, and mainly by Bloc and
Laymina in the future. Roassal itself is not changed.

## What is an R-tree?

Each node of the tree holds the smallest rectangle around everything below it. A
search only goes down the branches whose rectangle can hold an answer, so it visits
about log n nodes instead of all n objects.

```
   root: bounds of everything
    +--------------------------+
    | +---------+  +---------+ |
    | | a   b   |  |  c  d   | |   a point outside a node's rectangle
    | +---------+  +---------+ |   skips the whole branch
    +--------------------------+
```

As in Roassal, the tree is a height-balanced binary tree (AVL rotations); an object is
inserted into the child whose rectangle grows the least.

## Installation

```smalltalk
Metacello new
  baseline: 'ContainersRTree';
  repository: 'github://pharo-containers/Containers-RTree/src';
  load
```

## How to depend on it

```smalltalk
spec
   baseline: 'ContainersRTree'
   with: [ spec repository: 'github://pharo-containers/Containers-RTree/src' ].
```

## Basic usage

```smalltalk
tree := CTRTree new.
tree add: #a bounds: (0 @ 0 corner: 40 @ 40).
tree add: #b bounds: (20 @ 20 corner: 60 @ 60).

tree valuesAtPoint: 30 @ 30.                  "=> #(#a #b), bottom to top"
tree valueAtPoint: 30 @ 30 ifNone: [ nil ].   "=> #b, the topmost (last added)"
tree valuesIn: (50 @ 50 corner: 100 @ 100).   "=> #(#b)"

tree update: #a bounds: (100 @ 100 corner: 140 @ 140).  "#a moved, keeps its place in the order"
tree remove: #b.
tree bounds.                                  "=> (100@100) corner: (140@140)"
```

Objects that know their rectangle can be added directly:

```smalltalk
tree := CTRTree new.
tree boundsBlock: [ :element | element bounds ].
elements do: [ :each | tree add: each ].
```

## Differences with the Roassal R-tree

- **Any object.** Roassal entries must use its `RTEntry` trait (parent, entry index);
  here the rectangle is given when an object is added, or computed by a `boundsBlock:`.
- **Insertion order.** Answers come back in the order objects were added, so the last
  one is the topmost when rectangles overlap (Roassal sorts by its composite indexes).
  `update:bounds:` keeps the place of a moved object; adding an object again puts it on top.
- **Borders count.** A point on a border is inside, so rectangles of size 0 (points,
  thin lines) can be found.
- **Removal shrinks the rectangles above the removed object**, so searches do not
  keep visiting the space of removed objects.
- `includes:`, `size` and `boundsOf:` do not search the tree (an identity dictionary
  maps objects to their leaves).

## API

| Message | Answer |
|---|---|
| `add:bounds:`, `add:` (with `boundsBlock:`) | adds an object on top |
| `update:bounds:`, `update:` | moves an object, keeping its order |
| `remove:`, `remove:ifAbsent:`, `removeAll` | removes |
| `valuesAtPoint:` | objects whose rectangle holds the point, bottom to top |
| `valueAtPoint:ifNone:` | the topmost of them |
| `valuesIn:` | objects whose rectangle touches the rectangle, bottom to top |
| `bounds`, `boundsOf:` | rectangle of everything, of one object |
| `height`, `isBalanced` | shape of the tree |
| `do:` and the `Collection` protocol | in insertion order |

The tree compares rectangles only: a precise hit test (a circle, a curve) is up to
the caller, on the few objects answered.
