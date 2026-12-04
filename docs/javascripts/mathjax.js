window.MathJax = {
  tex: {
    inlineMath: [["\\(", "\\)"]],
    displayMath: [["\\[", "\\]"]],
    processEscapes: true,
    processEnvironments: true,
    macros: {
      radix: "12",
      dek: "\\mathrm{A}",
      el: "\\mathrm{B}",
      radixsep: ";",
      bTwelve: ["(#1)_{12}", 1],
      bTen: ["(#1)_{10}", 1],
      N: "\\mathbb{N}",
      Z: "\\mathbb{Z}",
      Q: "\\mathbb{Q}",
      val: "\\operatorname{val}",
      ord: "\\operatorname{ord}"
    }
  },
  options: {
    ignoreHtmlClass: ".*|",
    processHtmlClass: "arithmatex"
  }
};

document$.subscribe(() => {
  MathJax.startup.output.clearCache();
  MathJax.typesetClear();
  MathJax.texReset();
  MathJax.typesetPromise();
});
