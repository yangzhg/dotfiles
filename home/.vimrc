" Portable Vim configuration.

set nocompatible
let mapleader = ","

" Plugins are managed by vim-plug when it is installed. The installer can fetch
" plug.vim and run PlugInstall with: ./install.sh --with-deps
if filereadable(expand('~/.vim/autoload/plug.vim'))
  call plug#begin('~/.vim/plugged')
  Plug 'tpope/vim-surround'
  Plug 'tpope/vim-repeat'
  Plug 'tpope/vim-commentary'
  Plug 'tpope/vim-fugitive'
  Plug 'airblade/vim-gitgutter'
  Plug 'editorconfig/editorconfig-vim'
  Plug 'junegunn/fzf', { 'do': './install --all' }
  Plug 'junegunn/fzf.vim'
  Plug 'preservim/nerdtree'
  Plug 'preservim/tagbar'
  Plug 'itchyny/lightline.vim'
  Plug 'dense-analysis/ale'
  Plug 'neoclide/coc.nvim', { 'branch': 'release' }
  Plug 'sheerun/vim-polyglot'
  Plug 'jiangmiao/auto-pairs'
  Plug 'morhetz/gruvbox'
  call plug#end()
endif

set encoding=utf-8
set fileencoding=utf-8
set fileencodings=utf-8,ucs-bom,gb18030,big5,cp936,euc-jp,sjis,euc-kr,latin1
let &termencoding=&encoding

filetype plugin indent on
syntax enable

set history=1000
set confirm
set clipboard+=unnamed
set viminfo+=!
set iskeyword+=_,$,@,%,#,-

set writebackup
set backupext=.bak
set backupdir=~/.vim/tmp//,.
set directory=~/.vim/tmp//,.
set bufhidden=hide

set wildmenu
set ruler
set rulerformat=%20(%2*%<%f%=\ %m%r\ %3l\ %c\ %p%%%)
set cmdheight=2
set backspace=indent,eol,start
set whichwrap+=<,>,h,l
set mouse=a
set selection=exclusive
set selectmode=mouse,key
set shortmess=atI
set report=0
set noerrorbells
set novisualbell
set fillchars=vert:\ ,stl:\ ,stlnc:\
set showcmd
set showmatch
set matchtime=5
set ignorecase
set smartcase
set incsearch
set hlsearch
set listchars=tab:\|\ ,trail:.,extends:>,precedes:<,eol:$
set scrolloff=3
set laststatus=2
set statusline=%F%m%r%h%w\ [FORMAT=%{&ff}]\ [TYPE=%Y]\ [POS=%l,%v][%p%%]\ %{strftime(\"%d/%m/%y\ -\ %H:%M\")}

set ambiwidth=double
set autoindent
set smartindent
set cindent
set tabstop=4
set softtabstop=4
set shiftwidth=4
set expandtab
set formatoptions=tcrqn
set hidden
set updatetime=300
set completeopt=menuone,noinsert,noselect

if exists('&shortmess')
  set shortmess+=c
endif

if exists('&signcolumn')
  set signcolumn=yes
endif

if has('termguicolors')
  set termguicolors
endif

highlight OverLength ctermbg=red ctermfg=white guibg=red guifg=white
match OverLength '\%101v.*'
highlight StatusLine guifg=SlateBlue guibg=Yellow
highlight StatusLineNC guifg=Gray guibg=White

silent! colorscheme gruvbox

nnoremap <silent> <leader>h :nohlsearch<CR>
nnoremap <silent> <leader>n :NERDTreeToggle<CR>
nnoremap <silent> <leader>f :Files<CR>
nnoremap <silent> <leader>g :GFiles<CR>
nnoremap <silent> <leader>b :Buffers<CR>
nnoremap <silent> <leader>t :TagbarToggle<CR>
nnoremap <silent> <leader>gs :Git<CR>
nnoremap <silent> <leader>e :ALEDetail<CR>
nnoremap <silent> <leader>af :ALEFix<CR>
nnoremap <silent> <leader>rn <Plug>(coc-rename)
nnoremap <silent> gd <Plug>(coc-definition)
nnoremap <silent> gy <Plug>(coc-type-definition)
nnoremap <silent> gi <Plug>(coc-implementation)
nnoremap <silent> gr <Plug>(coc-references)
nnoremap <silent> K :call <SID>ShowDocumentation()<CR>

let g:NERDTreeShowHidden = 1
let g:NERDTreeMinimalUI = 1
let g:NERDTreeIgnore = ['\.pyc$', '\.o$', '\.class$', 'node_modules$', '\.git$']
let g:fzf_layout = { 'down': '40%' }
let g:gitgutter_enabled = 1
let g:lightline = { 'colorscheme': 'wombat' }
let g:ale_lint_on_text_changed = 'never'
let g:ale_lint_on_insert_leave = 1
let g:ale_fix_on_save = 0
let g:ale_completion_enabled = 0
let g:ale_sign_error = '>>'
let g:ale_sign_warning = '--'
let g:ale_fixers = {
      \ '*': ['remove_trailing_lines', 'trim_whitespace'],
      \ 'c': ['clang-format'],
      \ 'cpp': ['clang-format'],
      \ 'css': ['prettier'],
      \ 'go': ['gofmt', 'goimports'],
      \ 'html': ['prettier'],
      \ 'javascript': ['prettier'],
      \ 'json': ['prettier'],
      \ 'lua': ['stylua'],
      \ 'markdown': ['prettier'],
      \ 'python': ['black', 'isort'],
      \ 'rust': ['rustfmt'],
      \ 'scss': ['prettier'],
      \ 'sh': ['shfmt'],
      \ 'typescript': ['prettier'],
      \ 'typescriptreact': ['prettier'],
      \ 'yaml': ['prettier'],
      \ }
let g:EditorConfig_exclude_patterns = ['fugitive://.*']
let g:coc_global_extensions = [
      \ 'coc-clangd',
      \ 'coc-css',
      \ 'coc-go',
      \ 'coc-html',
      \ 'coc-json',
      \ 'coc-pyright',
      \ 'coc-rust-analyzer',
      \ 'coc-sh',
      \ 'coc-snippets',
      \ 'coc-tsserver',
      \ 'coc-yaml',
      \ ]

if exists('*coc#pum#visible')
  inoremap <silent><expr> <TAB>
        \ coc#pum#visible() ? coc#pum#next(1) :
        \ CheckBackspace() ? "\<TAB>" :
        \ coc#refresh()
  inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
  inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm() : "\<CR>"
endif

function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1] =~# '\s'
endfunction

function! s:ShowDocumentation() abort
  if exists('*CocAction') && CocAction('hasProvider', 'hover')
    call CocActionAsync('doHover')
  elseif &filetype ==# 'vim'
    execute 'help ' . expand('<cword>')
  else
    execute 'normal! K'
  endif
endfunction

function! s:GnuIndent() abort
  setlocal cinoptions=>4,n-2,{2,^-2,:2,=2,g0,h2,p5,t0,+2,(0,u0,w1,m1
  setlocal shiftwidth=2
  setlocal tabstop=8
endfunction

function! s:MyIndent() abort
  setlocal cinoptions=:0,g0,(0,w1,t0
  setlocal shiftwidth=4
  setlocal tabstop=4
  setlocal softtabstop=4
  setlocal smartindent
endfunction

function! s:RemoveTrailingSpace() abort
  if $VIM_HATE_SPACE_ERRORS !=# '0' && (&filetype ==# 'c' || &filetype ==# 'cpp' || &filetype ==# 'vim')
    normal! m`
    silent! %s/\s\+$//e
    normal! ``
  endif
endfunction

function! s:SetFileEncodings(encodings) abort
  let b:dotfiles_fileencodings_bak = &fileencodings
  let &fileencodings = a:encodings
endfunction

function! s:RestoreFileEncodings() abort
  if exists('b:dotfiles_fileencodings_bak')
    let &fileencodings = b:dotfiles_fileencodings_bak
    unlet b:dotfiles_fileencodings_bak
  endif
endfunction

augroup dotfiles
  autocmd!
  autocmd GUIEnter * set visualbell t_vb=

  autocmd FileType c,cpp call s:MyIndent()
  autocmd FileType diff setlocal shiftwidth=4 tabstop=4
  autocmd FileType html setlocal autoindent indentexpr= shiftwidth=2 softtabstop=2 tabstop=2
  autocmd FileType css,scss,javascript,typescript,typescriptreact,json,yaml setlocal shiftwidth=2 softtabstop=2 tabstop=2
  autocmd FileType markdown setlocal shiftwidth=2 softtabstop=2 tabstop=2 textwidth=100
  autocmd FileType go setlocal noexpandtab shiftwidth=4 tabstop=4 softtabstop=4
  autocmd FileType rust,lua setlocal expandtab shiftwidth=4 softtabstop=4 tabstop=4
  autocmd FileType sh,bash,zsh setlocal expandtab shiftwidth=2 softtabstop=2 tabstop=2
  autocmd FileType make setlocal noexpandtab
  autocmd FileType changelog setlocal textwidth=76
  autocmd FileType python setlocal expandtab smarttab shiftwidth=4 softtabstop=4

  autocmd BufEnter /usr/include/c++/* setfiletype cpp
  autocmd BufEnter /usr/* call s:GnuIndent()
  autocmd BufEnter *.cpp,*.cxx,*.hpp,*.ipp,*.c++,*.cc,*.h setfiletype cpp
  autocmd BufEnter *.c setfiletype c
  autocmd BufEnter *.js,*.jsx setfiletype javascript
  autocmd BufEnter *.ts setfiletype typescript
  autocmd BufEnter *.tsx setfiletype typescriptreact
  autocmd BufEnter *.go setfiletype go
  autocmd BufEnter *.rs setfiletype rust
  autocmd BufEnter *.lua setfiletype lua
  autocmd BufEnter *.sh setfiletype sh
  autocmd BufEnter Dockerfile,Containerfile,Dockerfile.* setfiletype dockerfile
  autocmd BufEnter *.tex setfiletype tex
  autocmd BufEnter *.f,*.for,*.f77,*.f90 setfiletype fortran

  autocmd BufWritePre * call s:RemoveTrailingSpace()
  autocmd FileType xml,html,c,cs,java,perl,shell,bash,cpp,python,vim,php,ruby setlocal number
  autocmd FileType html,text,php,vim,c,java,xml,bash,shell,perl,python setlocal textwidth=100
  autocmd FileType html,xml,xsl if filereadable(expand('~/.vim/plugin/closetag.vim')) | source ~/.vim/plugin/closetag.vim | endif

  autocmd BufReadPost *
        \ if line("'\"") > 0 && line("'\"") <= line("$") |
        \   execute "normal! g`\"" |
        \ endif

  autocmd BufReadPre *.nfo call s:SetFileEncodings('cp437') | setlocal ambiwidth=single
  autocmd BufReadPost *.nfo call s:RestoreFileEncodings()
augroup END
