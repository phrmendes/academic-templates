---
title: Lorem ipsum dolor sit amet
subtitle: "Article"
author: "Author"
bibliography: references.bib
nocite: "@*"
abstract: |
  \vspace{-1.5cm}
  \singlespacing
  \zeroIndent

  \nid \lipsum[1]

  \vspace{0.5cm}

  **Keywords**: Lorem, Ipsum.
---

# Introduction

```{=latex}
\lipsum[2]
```

# Main body

```{=latex}
\lipsum[2]
```

```{=latex}
\insertFigure{City}{0.6}{images/city.png}{fig:city}{City of London, 2024.}
```

```{=latex}
\lipsum[2]
```

> \lipsum[2]{} [@delgado2010]

```{=latex}
\lipsum[2]
```

# Conclusion

```{=latex}
\lipsum[2]
```

# References

::: {#refs}
:::
