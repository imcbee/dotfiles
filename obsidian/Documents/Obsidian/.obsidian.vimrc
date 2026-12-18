" " Have j and k navigate visual lines rather than logical ones
"nmap j gj
"nmap k gk

" Space leader, matching Neovim muscle memory where Obsidian supports it.
" This plugin build does not support let mapleader, so use literal <Space> chords.
unmap <Space>
exmap quickSwitcher obcommand switcher:open
nmap <Space>ff :quickSwitcher<CR>

exmap globalSearch obcommand global-search:open
nmap <Space>fw :globalSearch<CR>

" I like using H and L for beginning/end of line
nmap H ^
nmap L $

" Quickly remove search highlights
nmap <F9> :nohl<CR>

" Yank to system clipboard
set clipboard=unnamed

" Go back and forward with Ctrl+O and Ctrl+I
" (make sure to remove default Obsidian shortcuts for these to work)
exmap back obcommand app:go-back
nmap <C-o> :back<CR>
exmap forward obcommand app:go-forward
nmap <C-i> :forward<CR>

" Surround Commands
exmap surround_wiki surround [[ ]]
exmap surround_double_quotes surround " "
exmap surround_single_quotes surround ' '
exmap surround_backticks surround ` `
exmap surround_brackets surround ( )
exmap surround_square_brackets surround [ ]
exmap surround_curly_brackets surround { }

" NOTE: must use 'map' and not 'nmap'
map [[ :surround_wiki<CR>
nunmap s
vunmap s
map s" :surround_double_quotes<CR>
map s' :surround_single_quotes<CR>
map s` :surround_backticks<CR>
map sb :surround_brackets<CR>
map s( :surround_brackets<CR>
map s) :surround_brackets<CR>
map s[ :surround_square_brackets<CR>
map s] :surround_square_brackets<CR>
map s{ :surround_curly_brackets<CR>
map s} :surround_curly_brackets<CR>

" Maps pasteinto to Alt-p
map <A-p> :pasteinto

" Follow Link
exmap followLink :obcommand editor:follow-link
nmap gd :followLink<CR>

" Toggle Comment
exmap comment obcommand editor:toggle-comment
nmap gc :comment<CR>

" jsfile commands
" exmap nextHeading jsfile .mdHelpers.js {jumpHeading(true)}
" exmap prevHeading jsfile .mdHelpers.js {jumpHeading(false)}
" nmap ]] :nextHeading<CR>
" nmap [[ :prevHeading<CR>

" exmap upSkipFold jsfile .mdHelpers.js {moveUpSkipFold()}
" exmap downSkipFold jsfile .mdHelpers.js {moveDownSkipFold()}
" nmap k :upSkipFold
" nmap j :downSkipFold

" Emulate Folding https://vimhelp.org/fold.txt.html#fold-commands
exmap togglefold obcommand editor:toggle-fold
nmap zo :togglefold<CR>
nmap zc :togglefold<CR>
nmap za :togglefold<CR>

exmap unfoldall obcommand editor:unfold-all
nmap zR :unfoldall<CR>

exmap foldall obcommand editor:fold-all
nmap zM :foldall<CR>

exmap tabnext obcommand workspace:next-tab
nmap gt :tabnext<CR>
exmap tabprev obcommand workspace:previous-tab
nmap gT :tabprev<CR>


" Disable arrow keys
noremap <Up> <NOP>
noremap <Down> <NOP>
noremap <Left> <NOP>
noremap <Right> <NOP>
vnoremap <Up> <NOP>
vnoremap <Down> <NOP>
vnoremap <Left> <NOP>
vnoremap <Right> <NOP>

" Define Ex commands for Obsidian's history navigation
exmap back obcommand app:go-back
exmap forward obcommand app:go-forward

" Map Ctrl+O and Ctrl+I in Normal mode
nmap <C-o> :back
nmap <C-i> :forward
