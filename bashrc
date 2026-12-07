enable flyline 2>/dev/null || enable -f "$(brew --prefix)/lib/libflyline.dylib" flyline
alias vim='/opt/nvim/bin/nvim'
alias ll='pls -d std -d git -H false'
alias ls='pls -g true'

# arrow cycles between lavender and cyan
flyline create-prompt-widget animation \
  --name "ARROW" \
  --fps 4 \
  --ping-pong \
  '\e[38;2;203;166;247m❯\e[0m' \
  '\e[38;2;180;190;254m❯\e[0m' \
  '\e[38;2;137;180;250m❯\e[0m' \
  '\e[38;2;116;199;236m❯\e[0m'

# track slow commands quietly
flyline create-prompt-widget last-command-duration

#  prompt
PS1='\e[38;2;137;180;250m\W\e[0m ARROW '
RPS1='\e[2mFLYLINE_LAST_COMMAND_DURATION\e[0m'
PS2='\e[2m›\e[0m '

# minimal scrollback history
PS1_FINAL='\e[2m\W ›\e[0m '
RPS1_FINAL=''

# cursor glide without the bouncy overshoot
flyline set-cursor \
  --backend flyline \
  --style "#b4befe" \
  --interpolate 4 \
  --interpolate-easing out-cubic \
  --effect fade \
  --effect-speed 1.5

# switcheroo 
function sw () {
	if [ "$1" = "use" ] || [ "$2" = "use" ]; then
	   if output=$(switcheroo $@ 2> /dev/null); then
		   eval $output
		   echo "switching to $(basename $output)..."
		   return
		fi
	fi
	switcheroo $@
}

