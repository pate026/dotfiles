syntax on
set background=dark
colorscheme desert

" Käytettävyys ja numerointi
set number
set relativenumber
set mouse=a
set clipboard=unnamedplus

" Sisennykset (Python / C# / yleinen)
set tabstop=4
set shiftwidth=4
set expandtab
set autoindent

" Haku
set ignorecase
set smartcase
set incsearch

" Kopioi hiirellä maalattu teksti suoraan leikepöydälle
vnoremap <LeftRelease> "+y<LeftRelease>
