% CV and letter class for The Dark Side of Backlog brand. Compile with XeLaTeX or LuaLaTeX.
% White paper is the default. Options: dark (black page), photo (off by default), short (leaves out \more{...}).
% 60 / 30 / 10 as on the site: black ground, white type, grey bands behind each job. Red marks only the current one.
% Grid: one 8 px unit, 6 pt in print. Lines are 12 pt, margins and gaps are multiples of 6 pt.
% The six colours appear only as the line at the top of every page.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{hasmikcv}[2026/11/29 Hasmik Atanesyan CV]
\newif\ifcvprint \newif\ifcvphoto \newif\ifcvmeasure \newif\ifcvshort
\cvprinttrue                          % white paper unless "dark" is asked for
\DeclareOption{dark}{\cvprintfalse}
\DeclareOption{print}{\cvprinttrue}   % the old name for the default; still accepted
\DeclareOption{measure}{\cvmeasuretrue} % text 65ch wide, as on the site
\DeclareOption{short}{\cvshorttrue}
\DeclareOption{photo}{\cvphototrue}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax
\LoadClass[10pt,a4paper]{article}
\RequirePackage[a4paper,left=36pt,right=36pt,top=36pt,bottom=24pt]{geometry}
\RequirePackage{xcolor,graphicx,tikz,enumitem,needspace,fontspec}

\input{style/colours}
\input{style/type}
\RequirePackage[hidelinks]{hyperref}
\RequirePackage{hyperxmp} % the same properties as XMP
\input{style/page}
\input{style/details}
\input{style/header}
\input{style/entries}

% whose content. \cvdata is the folder to read first, \cvbase the folder to fall back to.
% The Makefile sets both. Without them, the sample is used.
% An application overrides only the files it has: \cvuse{summary} reads \cvdata/summary.tex
% if it exists, and \cvbase/summary.tex if not. The same works for one job, as experience/acme.
\providecommand\cvdata{data/sample}
\providecommand\cvbase{\cvdata}
\newcommand\cvuse[1]{\IfFileExists{\cvdata/#1.tex}{\input{\cvdata/#1}}{\input{\cvbase/#1}}}
