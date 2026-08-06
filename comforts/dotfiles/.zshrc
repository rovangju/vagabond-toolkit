#START=$(gdate +%s%3N)
# Eliminate Software Flow Control (XON/XOFF flow control)
stty -ixon

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
	source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

[[ ! -d /opt/homebrew/bin ]] || export PATH=/opt/homebrew/bin:$(/opt/homebrew/bin/brew --prefix)/opt/coreutils/libexec/gnubin:${PATH}
[[ ! -d /home/linuxbrew/.linuxbrew/sbin ]] || export PATH="/home/linuxbrew/.linuxbrew/sbin:$PATH"
[[ ! -d /home/linuxbrew/.linuxbrew/bin ]] || export PATH="/home/linuxbrew/.linuxbrew/bin:$PATH"
[[ ! -d ${HOME}/.docker/bin ]] || export PATH=${HOME}/.docker/bin:${PATH}
[[ ! -f /usr/local/share/antigen/antigen.zsh ]] || source /usr/local/share/antigen/antigen.zsh
[[ ! -f /usr/share/zsh-antigen/antigen.zsh ]] || source /usr/share/zsh-antigen/antigen.zsh
[[ ! -f /opt/homebrew/share/antigen/antigen.zsh ]] || source /opt/homebrew/share/antigen/antigen.zsh

antigen use oh-my-zsh
antigen bundle git # helpers like glo, gd, gs, gp, etc.
antigen bundle aliases # 'acs' - lists groups of aliases so you know what's aliased from where
antigen bundle terraform # Adds tf, tfv, tfa, tfp, tfc, tfd, etc helpers.
antigen bundle agkozak/zsh-z # add "z" command :P
antigen bundle zsh-users/zsh-syntax-highlighting
antigen bundle zsh-users/zsh-autosuggestions
antigen bundle wfxr/forgit@main
antigen bundle kubermatic/fubectl@main

antigen theme romkatv/powerlevel10k
antigen apply

alias kcgp="kubectl get pods -owide |awk '{print \$7 , \$1 , \$2 , \$3 , \$4 }' |sort |column -t"
alias ls="ls --color"
alias grw="./gradlew"
alias vimhosts="sudo vi /private/etc/hosts"
alias fdate="date +\"%Y%m%dT%H%M%S\""


export EDITOR=vim
export FZF_DEFAULT_COMMAND="find . -type f -not -path '*/\.git/*'"

if test -d "$HOME/.kube/configs"; then
	for file in $(find $HOME/.kube/configs -type f); do
		export KUBECONFIG="$KUBECONFIG:$file"
	done
fi

if command -v most > /dev/null 2>&1; then
	export PAGER="most"
fi

if command -v jenv > /dev/null 2>&1; then
	export PATH="$HOME/.jenv/shims:${PATH}"
	jhome() {
		export JAVA_HOME=$(jenv javahome)
	}
fi


if type brew &>/dev/null; then
	FPATH=$(brew --prefix)/share/zsh/site-functions:$FPATH
	autoload -Uz compinit
	compinit
fi

BASE16_SHELL="$HOME/.config/base16-shell/"
[ -n "$PS1" ] && \
    [ -s "$BASE16_SHELL/profile_helper.sh" ] && \
        source "$BASE16_SHELL/profile_helper.sh"


# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.os.zsh ]] || source ~/.os.zsh
[[ ! -f ~/.vim/plugged/fzf/shell/key-bindings.zsh ]] || source ~/.vim/plugged/fzf/shell/key-bindings.zsh
[[ ! -f ~/.vim/plugged/fzf/shell/completion.zsh ]] || source ~/.vim/plugged/fzf/shell/completion.zsh
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
[[ ! -d ~/go/bin ]] || export PATH=$PATH:~/go/bin
[[ ! -f ${HOME}/.kustomize ]] || source ${HOME}/.kustomize
[[ ! -d ${HOME}/.krew ]] || export PATH=${HOME}/.krew/bin:${PATH}


wx() {
	# change Paris to your default location
	local request="wttr.in/${1-West%20Fargo}"
	[ "$(tput cols)" -lt 125 ] && request+='?n'
	curl -H "Accept-Language: ${LANG%_*}" --compressed "$request"
}

# >>> conda initialize >>>

# Keep this before fzf 
bindkey -v
export keytimeout=1

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

autoload -U +X bashcompinit && bashcompinit

# Enable vim mode cursor changing 
cursor_mode() {
		# See https://ttssh2.osdn.jp/manual/4/en/usage/tips/vim.html for cursor shapes
		cursor_block='\e[2 q'
		cursor_beam='\e[6 q'

		function zle-keymap-select {
				if [[ ${KEYMAP} == vicmd ]] ||
						[[ $1 = 'block' ]]; then
						echo -ne $cursor_block
				elif [[ ${KEYMAP} == main ]] ||
						[[ ${KEYMAP} == viins ]] ||
						[[ ${KEYMAP} = '' ]] ||
						[[ $1 = 'beam' ]]; then
						echo -ne $cursor_beam
				fi
		}

		zle-line-init() {
				echo -ne $cursor_beam
		}

		zle -N zle-keymap-select
		zle -N zle-line-init
}

cursor_mode
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd v edit-command-line

# https://thevaluable.dev/zsh-install-configure-mouseless/
autoload -Uz select-bracketed select-quoted
zle -N select-quoted
zle -N select-bracketed
for km in viopp visual; do
	bindkey -M $km -- '-' vi-up-line-or-history
	for c in {a,i}${(s..)^:-\'\"\`\|,./:;=+@}; do
		bindkey -M $km $c select-quoted
	done
	for c in {a,i}${(s..)^:-'()[]{}<>bB'}; do
		bindkey -M $km $c select-bracketed
	done
done

export KIND_EXPERIMENTAL_PROVIDER=podman
#export GPG_TTY=$(tty)
export PYTHONPYCACHEPREFIX="$HOME/.cache/cpython/"
export GOPASS_CLIPBOARD_COPY_CMD=pbcopy
export GOPASS_CLIPBOARD_CLEAR_CMD="echo '' | pbcopy"
