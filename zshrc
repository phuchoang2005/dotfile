# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

source /usr/local/share/powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
# Sử dụng màu Xám đậm (hoặc màu mong muốn) và thêm thuộc tính bold.
# Điều này làm cho gợi ý nổi bật hơn trong khi vẫn mờ (faded).
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=blue,bold'
source /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Thiết lập ZSH_HIGHLIGHT_STYLES để thay đổi màu sắc.
# Các màu phổ biến: black, red, green, yellow, blue, magenta, cyan, white.

# Thiết lập ZSH_HIGHLIGHT_STYLES để có màu sắc đậm và nổi bật hơn.
# Sử dụng 'bold' để làm cho màu nổi lên rõ rệt.
# Cấu hình màu sắc cho zsh-syntax-highlighting, tối ưu cho theme tối/Solarized.

# ZSH_HIGHLIGHT_STYLES[<element>]='<style>'
# Các style phổ biến: fg=<color>, bold, underline, reverse
typeset -A ZSH_HIGHLIGHT_STYLES
# 1. Lệnh Hợp lệ (Ví dụ: ls, cd, grep)
# Màu xanh lá (green) sáng, làm đậm (bold) để nổi bật.
ZSH_HIGHLIGHT_STYLES[command]='fg=green,bold'

# 2. Lệnh KHÔNG hợp lệ / Lỗi (Lỗi đánh máy, lệnh không tồn tại)
# Màu đỏ (red) sáng, làm đậm và gạch chân (underline) để báo hiệu lỗi rõ ràng.
ZSH_HIGHLIGHT_STYLES[unrecognised-token]='fg=red,bold,underline'

# 3. Đối số/Tham số (Arguments)
# Màu trắng (white) hoặc màu nền (base-color) của Solarized để chúng dễ đọc.
ZSH_HIGHLIGHT_STYLES[argument]='fg=white,bold'

# 4. Tên file/Đường dẫn (Path)
# Màu xanh dương (blue) sáng, BOLD.
ZSH_HIGHLIGHT_STYLES[path]='fg=blue,bold'

# 5. Các biến môi trường (Variables - Ví dụ: $HOME)
# Màu Cyan (xanh ngọc) sáng để phân biệt chúng là giá trị.
ZSH_HIGHLIGHT_STYLES[variable]='fg=cyan,bold'

# 6. Toán tử và Ký tự phân cách (Ví dụ: |, &&)
# Màu vàng (yellow) sáng, BOLD.
ZSH_HIGHLIGHT_STYLES[operator]='fg=yellow,bold'

# 7. Chuỗi (Strings - Ví dụ: "đây là chuỗi")
# Màu vàng (yellow) hoặc Magenta.
ZSH_HIGHLIGHT_STYLES[single-quoted-string]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[double-quoted-string]='fg=yellow'
source /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
# ---- Eza (better ls) -----

alias ls="eza --icons=always --long --git --no-time --no-user"
# ---- Zoxide (better cd) ----
# ---- Zoxide (better cd) ----
eval "$(zoxide init zsh)"

alias cd="z"

# Added by Antigravity
export PATH="/Users/phuchoang/.antigravity/antigravity/bin:$PATH"

# Added by Antigravity
export PATH="/Users/phuchoang/.antigravity/antigravity/bin:$PATH"

# Added by Antigravity IDE
export PATH="/Users/phuchoang/.antigravity-ide/antigravity-ide/bin:$PATH"
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

export PATH="/usr/local/opt/openjdk@21/bin:$PATH"

JAVA_HOME=/usr/local/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home

# Ép hệ thống dùng fd/rg ngầm khi gọi các lệnh thông thường
if command -v fd >/dev/null 2>&1; then
    alias find=fd
fi

if command -v rg >/dev/null 2>&1; then
    alias grep=rg
fi

export PATH="/usr/local/Cellar/bash/5.3.15/bin:$PATH"
export PATH="/usr/local/Cellar/tmux/3.6b/bin:$PATH"

alias vi="nvim"
alias cat="bat"
export BAT_THEME=solarized_osaka_dark
eval "$(fzf --zsh)"

export FZF_DEFAULT_OPTS=$FZF_DEFAULT_OPTS'
  --color=fg:#d0d0d0,fg+:#d0d0d0,bg:#121212,bg+:#262626
  --color=hl:#5f87af,hl+:#5fd7ff,info:#afaf87,marker:#87ff00
  --color=prompt:#d7005f,spinner:#af5fff,pointer:#af5fff,header:#87afaf
  --color=border:#262626,label:#aeaeae,query:#d9d9d9
  --border="rounded" --border-label="" --preview-window="border-rounded" --prompt="> "
  --marker=">" --pointer="◆" --separator="─" --scrollbar="│"'

export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"

# Advanced customization of fzf options via _fzf_comprun function
# - The first argument to the function is the name of the command.
# - You should make sure to pass the rest of the arguments to fzf.
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
    export|unset) fzf --preview "eval 'echo \${}'"                       "$@" ;;
    ssh)          fzf --preview 'dig {}'                                 "$@" ;;
    *)            fzf --preview "--preview 'bat -n --color=always --line-range :500 {}'" "$@" ;;
  esac
}
