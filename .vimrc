" =============================================================================
" .vimrc — Better Vim Experience
" =============================================================================

" --- General ---
set nocompatible
set encoding=utf-8
set fileencoding=utf-8
set fileformats=unix,dos,mac
set backspace=indent,eol,start
set hidden
set autoread
set mouse=a
set clipboard=unnamedplus
set belloff=all

" --- Line Numbers ---
set number
set relativenumber

" --- Syntax & Colors ---
syntax on
filetype plugin indent on
set background=dark
silent! colorscheme desert
set termguicolors

" --- Search ---
set hlsearch
set incsearch
set ignorecase
set smartcase

" --- Indentation ---
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set autoindent
set smartindent

" --- UI ---
set ruler
set showcmd
set showmode
set laststatus=2
set wildmenu
set wildmode=longest:full,full
set scrolloff=8
set sidescrolloff=8
set cursorline
set showmatch
set matchtime=2
set signcolumn=yes
set wrap
set linebreak
set colorcolumn=100

" --- Performance ---
set lazyredraw
set ttyfast
set updatetime=300
set timeoutlen=500

" --- File Handling ---
set noswapfile
set nobackup
set nowritebackup
set undofile
if has('win32')
  set undodir=$HOME/vimfiles/undodir
else
  set undodir=~/.vim/undodir
endif
silent! call mkdir(&undodir, 'p')

" --- Status Line ---
set statusline=
set statusline+=%#PmenuSel#
set statusline+=\ %f
set statusline+=\ %m%r
set statusline+=%=
set statusline+=%#CursorColumn#
set statusline+=\ %y
set statusline+=\ %{&fileencoding?&fileencoding:&encoding}
set statusline+=\ [%{&fileformat}]
set statusline+=\ %l:%c
set statusline+=\ %p%%
set statusline+=\ 

" --- Key Mappings ---
let mapleader = " "

" jj to exit insert mode
inoremap jj <Esc>

" Quick save / quit
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <leader>x :x<CR>

" Clear search highlight
nnoremap <leader><space> :nohlsearch<CR>

" Better window navigation
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Resize splits
nnoremap <leader>+ :resize +5<CR>
nnoremap <leader>- :resize -5<CR>
nnoremap <leader>> :vertical resize +5<CR>
nnoremap <leader>< :vertical resize -5<CR>

" Move lines up/down in visual mode
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

" Keep cursor centered when scrolling
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv

" Buffer navigation
nnoremap <leader>bn :bnext<CR>
nnoremap <leader>bp :bprevious<CR>
nnoremap <leader>bd :bdelete<CR>
nnoremap <leader>bl :ls<CR>

" Tab navigation
nnoremap <leader>tn :tabnew<CR>
nnoremap <leader>tc :tabclose<CR>
nnoremap <leader>to :tabonly<CR>

" Quick edit vimrc
nnoremap <leader>ev :edit $MYVIMRC<CR>
nnoremap <leader>sv :source $MYVIMRC<CR>

" Yank to end of line (consistent with D and C)
nnoremap Y y$

" Don't lose register on paste in visual mode
vnoremap p "_dP

" --- Netrw (built-in file explorer) ---
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_browse_split = 4
let g:netrw_altv = 1
let g:netrw_winsize = 25
nnoremap <leader>e :Lexplore<CR>

" --- Auto Commands ---
augroup custom_autocmds
  autocmd!
  " Return to last edit position when opening files
  autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
  " Remove trailing whitespace on save
  autocmd BufWritePre * :%s/\s\+$//e
  " Auto-source vimrc on save
  autocmd BufWritePost .vimrc source %
augroup END
