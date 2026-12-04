set nocompatible
if v:lang =~ "utf8$" || v:lang =~ "UTF-8$"
  set fileencodings=utf-8,latin1
endif

" vim-plug -----------------------------------------------
" bootstrap vim-plug itself on first run
if empty(glob('~/.vim/autoload/plug.vim'))
  silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs
    \ https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin('~/.vim/plugged')

Plug 'kien/ctrlp.vim'
Plug 'othree/eregex.vim'
Plug 'dag/vim-fish'
Plug 'scrooloose/nerdtree'
Plug 'saltstack/salt-vim'
Plug 'majutsushi/tagbar'
Plug 'tpope/vim-fugitive'
Plug 'gisraptor/vim-lilypond-integrator'
Plug 'dracula/vim', { 'as': 'dracula' }
Plug 'Glench/Vim-Jinja2-Syntax'
Plug 'PProvost/vim-ps1'
Plug 'vim-python/python-syntax'
Plug 'tpope/vim-markdown'

" also enables filetype plugin/indent and syntax
call plug#end()

" install plugins that are missing, e.g. when plug.vim exists but ~/.vim/plugged does not
if !empty(filter(copy(g:plugs), '!isdirectory(v:val.dir)'))
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif
" ----------------------------------------------------------

" python docstring folding ---------------------------------
syn region  pythonString matchgroup=pythonTripleQuotes
  \ start=+[uU]\=\z('''\|"""\)+ end="\z1" keepend fold
  \ contains=pythonEscape,pythonSpaceError,pythonDoctest,@Spell
" ----------------------------------------------------------

" gvim -----------------------------------------------------
if &t_Co > 2 || has("gui_running")
  syntax on
  silent! colorscheme dracula
  set hlsearch
endif
if has("gui_running")
  set lines=42
  set columns=112
  set guioptions-=l
  set guioptions-=r
  set guioptions-=L
  set guioptions-=R
  set guioptions-=T
  set guioptions-=m
endif
if &term=="xterm"
  set t_Co=8
  set t_Sb=^[4%dm
  set t_Sf=^[3%dm
endif
if has("autocmd")
  autocmd BufReadPost *
  \ if line("'\"") > 0 && line ("'\"") <= line("$") |
  \   exe "normal g'\"" |
  \ endif
  autocmd GuiEnter * set vb t_vb=
endif
" ----------------------------------------------------------

" tab complete ---------------------------------------------
function! InsertTabWrapper(direction)
  let col = col('.') - 1
  if !col || getline('.')[col - 1] !~ '\k'
    return "\<tab>"
  elseif "backward" == a:direction
    return "\<c-p>"
  else
    return "\<c-n>"
  endif
endfunction

inoremap <silent> <TAB>   <C-R>=InsertTabWrapper ("backward")<CR>
inoremap <silent> <S-TAB> <C-R>=InsertTabWrapper ("forward")<CR>
" ----------------------------------------------------------

" maps -----------------------------------------------------
map <F4> :set spell!<CR>
map <F6> :NERDTreeToggle<CR>
map <F7> :TagbarToggle<CR>
map <F9> :nohl<CR>
imap <F9> <C-O><F9>
map ,b :Git blame<CR>
" windows
map <A-h> :wincmd h<CR>
map <A-j> :wincmd j<CR>
map <A-k> :wincmd k<CR>
map <A-l> :wincmd l<CR>
" tabs
map ,t <ESC>:tabnew<CR>
map ,T <ESC>:tabnew<CR><F6><F7><C-w>w<C-p>
map ,c <ESC>:tabclose<CR>
nnoremap <A-S-F1> 1gt
nnoremap <S-h> gT
nnoremap <S-l> gt
" lines
inoremap <C-h> <C-o>h
inoremap <C-j> <C-o>j
inoremap <C-k> <C-o>k
inoremap <C-l> <C-o>l
"  vimrc editing
map ,v <ESC>:tabnew<CR>:e ~/.vimrc<CR>
map <silent> ,V :source ~/.vimrc<CR>:filetype detect<CR>:exe ":echo 'vimrc reloaded'"<CR>
" ----------------------------------------------------------

" settings -------------------------------------------------
augroup fix_formatoptions
  autocmd!
  autocmd FileType * setlocal formatoptions=crqnj
augroup END

function! GetCanonicalWorkingDirectory()
    return fnamemodify(getcwd(), ':p:~')
endfunction

" number of characters selected in visual mode, for the statusline;
" empty outside visual mode
function! VisualSelectionCount()
  if mode() !~# "[vV\<C-v>]"
    return ''
  endif
  let l:wc = wordcount()
  return ' [' . get(l:wc, 'visual_chars', 0) . ' chars selected]'
endfunction

set t_vb=
set visualbell
set t_vb=

set autoindent
set backspace=2
set cmdheight=2
set comments="s1:/*,mb:*,ex:*/,://,b:#,:%,:XCOMM,n:>,fb:-,;,!"
set copyindent
set expandtab
set foldmethod=indent
set foldignore=
set guifont=Monospace\ 10
set hlsearch
set history=1024
set incsearch
set infercase
set linebreak
set mouse=a
set mousehide
set wrap
set pastetoggle=<F8>
set ruler
set scrolloff=5
set shiftround
set shiftwidth=4
set showcmd
set showmatch
set sidescroll=1
set sidescrolloff=10
set smartcase
set smartindent
set smarttab
set spelllang=en_us
set softtabstop=8

" https://unix.stackexchange.com/a/243667
set statusline=
set statusline+=%{fugitive#statusline()}
set statusline+=\ %f\ %h%w%m%r
set statusline+=%{VisualSelectionCount()}
"set statusline+=\ %#warningmsg#%{SyntasticStatuslineFlag()}%*
set statusline+=%=%(%l,%c%V\ \ %=\ \ %P%)

set textwidth=128
set tabstop=8
set titlestring=%{GetCanonicalWorkingDirectory()}
set viminfo='20,\"1024
set wildmode=list:longest

let g:markdown_fenced_languages = ['html', 'python', 'bash=sh']
let g:markdown_syntax_conceal = 0
let g:markdown_minlines = 128

let g:python_highlight_all = 1
" ----------------------------------------------------------

" local config ---------------------------------------------
try
  silent! source ~/.vim/vimrc.local
catch
endtry
" ----------------------------------------------------------
