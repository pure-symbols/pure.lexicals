#!/usr/bin/env bash

libs () ( Libs "$@" ) && 
Libs () 
{
	subs () 
	(
		lang () ( _lang_tool "$@" && : ) && 
		frames () ( PKG_SUBS="${PKG_SUBSLANG:-${PKG_SUBS:-subs lang}}" _frame_subs "$@" && : ) && 
		kwargs () ( _frame_kwargs "$@" && : ) && 
		: :: && 
		Subs "$@" && 
		: ) && 
	
	Subs () 
	{
		_set_tool () 
		(
			#.	__a__="$(alias)"
			#.	alias a=a b=b
			#.	alias | _set_tool diff "$__a__"
			#.	_set_tool diff "$__a__" <(alias)
			#:>	out: `alias a='a'` and `alias b='b'`
			diff () 
			(
				grep -x -F -f <( echo "$1" ) -v -- "${2:--}" && 
				: ) && 
			: :: && 
			
			#.	( echo a ; echo b ; echo c ) | _set_tool intersect $'c\nd\ne'
			#:>	out: `c`
			intersect () 
			(
				grep -x -F -f <( echo "$1" ) -- "${2:--}" && 
				: ) && 
			
			"$@" && 
			: ) && 
		
		_lang_tool () 
		(
			trim_line () 
			(
				while IFS="${SPACE_CHR:-${IFS}}" read -r -- _trimed ;
				do echo "${_trimed}" && :; done && 
				: ) && 
			
			help_alias () 
			(
				cat - | 
					SPACE_CHR="${IFS}" trim_line | 
					awk '{sub(/^alias /, ""); print}' | 
					while IFS== read -r -- a b ;
					do echo "- ${a}: means ${b}." && :; done | 
					awk '{print} BEGIN { print "'"${SUB_HINTS:-sub command(s) here:}"'" }'
					cat - && 
				#: only run if having args ...
				for _ in "$@" ;
				do 
					echo && 
					echo your command: "$@" && 
					"${@}__helper__" && 
					:; 
				return $? ; done && 
				: ) && 
			
			alias_un () 
			(
				cat - | 
					SPACE_CHR="${IFS}" trim_line | 
					awk '{sub(/^alias /, ""); print}' | 
					while IFS== read -r -- a b ;
					do 
						_name="$(echo $a)" && 
						_body="$(eval echo "$b")" && 
						test "$_name" != "$_body" && 
						echo "unalias -- $_name ${SP:-;}" && 
						:; 
					done | 
					cat - && 
				: ) && 
			
			alias_fn () 
			(
				cat - | 
					SPACE_CHR="${IFS}" trim_line | 
					awk '{sub(/^alias /, ""); print}' | 
					while IFS== read -r -- a b ;
					do 
						_name="$(echo $a)" && 
						_body="$(eval echo "$b")" && 
						test "$_name" != "$_body" && 
						echo "function $_name () ( $_body "'"$@"'" ) ${SP:-&&} " && 
						:; 
					done | 
					cat - && 
				: ) && 
			
			alias_hp () 
			(
				cat - | 
					SPACE_CHR="${IFS}" trim_line | 
					awk '{sub(/^alias /, ""); print}' | 
					while IFS== read -r -- a b ;
					do 
						_name="$(echo $a)" && 
						_body="$(eval echo "$b")" && 
						test "$_name" != "$_body" && 
						echo "function ${_name}__helper__ () ( ${_body}__helper__ "'"$@"'" ) ${SP:-&&} " && 
						:; 
					done | 
					cat - && 
				: ) && 
			
			alias_nm () 
			(
				cat - | 
					SPACE_CHR="${IFS}" trim_line | 
					awk '{sub(/^alias /, ""); print}' | 
					while IFS== read -r -- a b ;
					do 
						echo "$(echo $a)" && 
						:; 
					done | 
					cat - && 
				: ) && 
			
			: :: && 
			"$@" && 
			: ) && 
		
		
		#. eval "$(_frame_subs codes_head)" && 
		#. eval "$(_frame_subs codes_tail)" && 
		_frame_subs () 
		(
			PKG_SUBS="${PKG_SUBSLANG:-${PKG_SUBS:-Subs _lang_tool}}" && 
			NAMEMARK_MORE="${NAMEMARK_MORE:-${MARK_MORE:-}}" && 
			
			_HELP_BODY_SUBS="SUB_HINTS='${SUB_HINTS:-}' "'sub-help help_alias "$@"' && 
			_HELP_BODY_BUTN='builtin help "$@"' && 
			case "$(echo "${EVAL_PLACE:-inside}" | tr -- '[:upper:]' '[:lower:]')" 
			in 
				(i|in|inside|inner)      _help_ctrl='i'  ;; 
				(o|out|outside|outter)   _help_ctrl=''   ;; 
				(*) 1>&2 echo '[ERROR]: subs: frames: EVAL_PLACE: only support `inside` or `outside`.' ; return 7 ;; 
			esac && 
			
			: 亓可别名 去别承体 && 
			: 亓可助令 略别详体 && 
			
			codes_head () 
			(
				echo '
					{
						! { &>/dev/null local ; } || 
						{
							local __aliases_home__'"$NAMEMARK_MORE"' ;
							local __aliases_ende__'"$NAMEMARK_MORE"' ;
							local __aliases__'"$NAMEMARK_MORE"' ;
						} ;
						:; 
					} && 
					__aliases_home__'"$NAMEMARK_MORE"'="$(alias)" && 
					: ' && 
				: ) && 
			codes_tail () 
			(
				echo '
					alias sub-help=aliases && aliases () 
					( echo "$__aliases__'"$NAMEMARK_MORE"'" | '"${PKG_SUBS}"' "${@:-help_alias}" && : ) && 
					
					__aliases_ende__'"$NAMEMARK_MORE"'="$(alias)" && 
					__aliases__'"$NAMEMARK_MORE"'="$(
						echo "$__aliases_ende__'"$NAMEMARK_MORE"'" | 
							'"${PKG_SUBS}"' _set_tool diff "$__aliases_home__'"$NAMEMARK_MORE"'" | 
							cat -)" && 
					
					eval "
						{ $(aliases cat | SP='"';'"' '"${PKG_SUBS}"' alias_un) :; } && 
						$(aliases cat | SP='"'&&'"' '"${PKG_SUBS}"' alias_fn)
						$(aliases cat | SP='"'&&'"' '"${PKG_SUBS}"' alias_hp)
						: " && 
					
					help () 
					( 
						for _ in '"$_help_ctrl"' $(echo "$1" | '"${PKG_SUBS}"' _set_tool intersect "$(aliases cat | '"${PKG_SUBS}"' alias_nm)") ;
						do 
							{ '"{ ${_HELP_BODY_SUBS} ; } || { ${_HELP_BODY_BUTN} ; }"' ; } ;
						return $? ; done && 
						{ '"{ ${_HELP_BODY_BUTN} ; }"' ; } ; return $? && 
						: ) && 
					: ' && 
				: ) && 
			: :: && 
			"$@" && 
			: ) && 
		
		_frame_kwargs () 
		(
			#. eval "$(codes_bool SHOW_HINTS y)" && 
			#. eval "$(codes_bool IS_BARE '')" && 
			codes_bool () 
			(
				: 其音嵌之 其出用之 && 
				local NAME_EMBEDDED="${1:-${NAME_EMBEDDED:-}}" && 
				local BOOL_DEFAULT="${2:-${BOOL_DEFAULT:-}}" && 
				echo '
					case "$(echo "${'"$NAME_EMBEDDED"':-'"$BOOL_DEFAULT"'}" | tr -- '"'"'[:lower:]'"'"' '"'"'[:upper:]'"'"')" 
					in 
						(Y|YES|T|TRUE|O|ON|OK)    __'"$NAME_EMBEDDED"'__=true ;; 
						(N|NO|F|FALSE|X|OFF|NOT)  __'"$NAME_EMBEDDED"'__=false ;; 
						(*) 1>&2 echo Err: unknown kwargs '"$NAME_EMBEDDED"': "'"'"'${'"$NAME_EMBEDDED"'}'"'"'": only support true/false. ; return 13 ;; 
					esac && 
					: ' && 
				: ) && 
			
			#. choose_bool REPLIES_BARE_STAT y '1>&2' ''
			#. choose_bool SKIP_BARE_UPWEAR no 'bare_play updator' '_cmnd_tools _run_identity' && 
			#. $(choose_bool SKIP_BARE_UPWEAR no 'bare_play updator' '_cmnd_tools _run_identity') && 
			choose_bool () 
			(
				: 其能分之 其用择之 && 
				local BOOL_NAME_EMBEDDED="${1:-${BOOL_NAME_EMBEDDED:-}}" && 
				local BOOL_DEFAULT="${2:-${BOOL_DEFAULT:-}}" && 
				{ shift 2 ; :; } && 
				local _echo_A="${1:-}" && shift && 
				local _echo_B="${1:-}" && shift && 
				if eval "
				$(codes_bool "${BOOL_NAME_EMBEDDED}" "${BOOL_DEFAULT}")" '&&' '
				$__'"$BOOL_NAME_EMBEDDED"'__' ;
					then echo "${_echo_A}" ;
					else echo "${_echo_B}" ;
				fi && 
				: ) && 
			
			#. if "$(as_bool SHOW_HINTS y)" ; then ...; else ...; fi && 
			#. if "$(as_bool IS_BARE '')" ; then ...; else ...; fi && 
			as_bool () 
			(
				: 嵌亓音 出亓内 用以得 && 
				local NAME_EMBEDDED="${1:-${NAME_EMBEDDED:-}}" && 
				local BOOL_DEFAULT="${2:-${BOOL_DEFAULT:-}}" && 
				eval "$(codes_bool "${NAME_EMBEDDED}" "${BOOL_DEFAULT}")" && 
				eval echo '$__'"${NAME_EMBEDDED}"'__' && 
				: )
			
			: :: && 
			"$@" && 
			: ) && 
		
		: :: && 
		"$@" && 
		:;
	} && 
	
	
	_cmnd_tools () 
	(
		_returns () ( return $1 ) && 
		_booled_returns () ( ! _returns $1 ) && 
		_curr_dir () ( cd "${1:-.}" && basename "$(shift ; pwd "$@")" ) && 
		_curr_ellipath () ( cd "${1:-.}" && echo ".../$(
			read -r -- pwd < <(echo "$(shift ; pwd "$@")") && 
			echo "$(dirname "$pwd" | xargs basename)/$(basename "$pwd")" && 
			: )" ) && 
		_run_identity () ( "$@" ) && 
		_assert_path () 
		(
			for _p in "$@" ;
			do 
				(&>/dev/null cd "${_p}") || 
				{ 1>&2 echo Assert path: "'${_p}'" not found .. ; return 69 ; } && 
				:; 
			done && 
			: ) && 
		
		_std_exec () 
		(
			#. (echo true | _cmnd_tools _std_exec once) ; echo $?
			#. (echo true | _cmnd_tools _std_exec once) && echo a || echo x
			#. echo true | _cmnd_tools _std_exec once echo status is:
			#. xx () ( echo true | tee >(_cmnd_tools _std_exec once echo ::HAHA:: '~') | cat )
			#. xx () ( echo true | tee >(1>&2 _cmnd_tools _std_exec once echo ::HAHA:: '~') | cat )
			#. xx () ( echo true | tee >(true && 1>&2 _cmnd_tools _std_exec once echo ::HAHA:: '~') | _cmnd_tools _std_exec once "$@" )
			once () 
			(
				read -r -- xs && 
				"$@" ${xs} && 
				: ) && 
			
			#. echo 'true' | _cmnd_tools _std_exec lines
			lines () 
			(
				while read -r -- line ;
				do "$@" $line && :; done && 
				: ) && 
			: :: && 
			"$@" && 
			: ) && 
		
		#. eval "$(FD_TTY=9 _cmnd_tools _retry_asking init_codes)" && 
		#. eval "$(FD_TTY=9 _cmnd_tools _retry_asking body_codes)" && 
		#. ... 9</dev/tty
		#. :
		#.	_taste_asking () 
		#.	(
		#.		eval "$(FD_TTY=9 _cmnd_tools _retry_asking init_codes)" && 
		#.		while true; do echo x ; eval "$(FD_TTY=9 _cmnd_tools _retry_asking body_codes)" && :; done && 
		#.		: ) 9</dev/tty && 
		#.	:
		#.	_taste_asking_x () 
		#.	(
		#.		0< <(
		#.			eval "$(FD_TTY=9 _cmnd_tools _retry_asking init_codes)" && 
		#.			while true; do echo x ; 1>&2 eval "$(FD_TTY=9 _cmnd_tools _retry_asking body_codes)" && :; done && 
		#.			: ) awk '{print "~~~",$0}' && 
		#.		: ) 9</dev/tty && 
		#.	:
		_retry_asking () 
		(
			PKG_ASKING="${PKG_ASKING:-_cmnd_tools _retry_asking}" && 
		#.	:
			FD_TTY="${FD_TTY:-${TTY_FD:-9}}" && 
			
			: 其尝适询 && 
			__chunk_asker () 
			(
				echo '
					0<&'"$FD_TTY"' read -p ":: try-asking: How many times you want to retry then ? :: " -r -- _rests_tryasking && 
					echo :: try-asking: you inputed "'"'"'$_rests_tryasking'"'"'" as "$((_rests_tryasking--))". && 
					: ' && 
				: ) && 
			__chunk_verifier () 
			(
				echo '
					echo :: try-asking: rested times of that trying: "$((_rests_tryasking))". && 
					if eval "$('"${PKG_ASKING}"' __chunk_chktiming)" ; 
						then echo :: try-asking: Break. ; break ;
						else echo :: try-asking: Then: "$((--_rests_tryasking))" ;
					fi && 
					: ' && 
				: ) && 
			__chunk_asktiming () 
			(
				echo '
					_cmnd_tools _booled_returns "$((_rests_tryasking == 0))" && 
					: ' && 
				: ) && 
			__chunk_chktiming () 
			(
				echo '
					_cmnd_tools _booled_returns "$((_rests_tryasking < 0))" && 
					: ' && 
				: ) && 
			
			init_codes () 
			(
				echo '
					local _rests_tryasking="${ASKING_MAXTRY:-${MAXTRY_ASKING:-0}}" && 
					: ' && 
				: ) && 
			body_codes () 
			(
				echo '
					if eval "$('"${PKG_ASKING}"' __chunk_asktiming)" ; 
					then 
						eval "$('"${PKG_ASKING}"' __chunk_asker)" && 
						eval "$('"${PKG_ASKING}"' __chunk_chktiming)" && 
						eval "$('"${PKG_ASKING}"' __chunk_verifier)" && 
						:; 
					else 
						eval "$('"${PKG_ASKING}"' __chunk_verifier)" && 
						:; 
					fi && : ' && 
				: ) && 
			: :: && 
			"$@" && 
			: ) && 
		
		: :: && 
		"$@" && 
		: ) && 
	
	
	_param_tools () 
	(
		params_roll () 
		(
			for x in "$@" ;
			do "${OUTER_FN:-echo}" "${x}" && :; done && 
			: ) && 
		
		params_take () 
		(
			head () ( echo "$1" && : ) && 
			tail () ( shift 1 && params_roll "$@" && : ) && 
			home () ( params_roll "$@" | head -n "$(($# - 1))" && : ) && 
			ende () ( shift "$(($# - 1))" && params_roll "$@" && : ) && 
			: :: && 
			"$@" && 
			: ) && 
		
		flatten_line () 
		(
			while read -r -- line ;
			do OUTER_FN="${FLATTER_FN:-echo}" "${@:-params_roll}" $line && :; done && 
			: ) && 
		
		: :: && 
		"$@" && 
		: ) && 
	
	
	_ctrl_tools () 
	(
		#. ( echo 1 ; echo ::2 ; echo ::3 ; echo ::4 ; echo 5 ; sleep 10 ) | ELLIPSIS_SHOW=y LINES_MAX=2 _ctrl_tools _wait_outs    #> out 1, ::2, ... after 10 sec. waites.
		#. ( echo 1 ; echo ::2 ; echo ::3 ; echo ::4 ; echo 5 ; sleep 10 ) | ELLIPSIS_SHOW=y LINES_MAX=2 _ctrl_tools _wait_outs :: #> out ::2, ::3, ... after 10 sec. waites.
		#. ( echo 1 ; echo ::2 ; echo ::3 ; echo ::4 ; echo 5 ; sleep 10 ) | ELLIPSIS_SHOW=x LINES_MAX=2 _ctrl_tools _wait_outs :: #> out ::2, ::3 after 10 sec. waites.
		_wait_outs () 
		(
			PAT="$*" ELLIPSIS_SHOW="${ELLIPSIS_SHOW:-Yes}" awk -v max="${LINES_MAX:-6}" -- ' 
			BEGIN { pat = ENVIRON["PAT"] ; ell_show = toupper(ENVIRON["ELLIPSIS_SHOW"]) ~ /^(Y|YES|T|TRUE)$/ }
			$0 ~ pat { if (c < max) { a[++c] = $0 } else if (ell_show && c == max) { a[++c] = "..." } else { next } }
			END { for (i = 1; i < 1 + c; i++) print a[i] }' && 
			: ) && 
		
		#. ( echo a ; echo b ; sleep 3 ; echo c ) | FD_TEE=2 _ctrl_tools _wait_tee awk -- '{ print "xx", $0 } BEGIN { print "ABC:" }'
		_wait_tee () 
		(
			echo "$( { 1>&"${FD_TEE:-${TEE_FD:-${TEETO_FD:-2}}}" echo "$( { tee >(1>&3 "$@") 1>&4 ; } 3>&1 )" ; } 4>&1 )" && 
			: ) && 
		
		: :: && 
		"$@" && 
		: ) && 
	
	: :: && 
	"$@" && 
	:;
} && 


eval "$(SUB_HINTS='git-deck alias(es) here:' EVAL_PLACE=out MARK_MORE=GIT_DECKS PKG_SUBS='libs subs lang' libs subs frames codes_head)" && 

git_decks__helper__ () 
(
	echo && 
	echo 'The *Git Deck Aides* is an assistant for git to give levers/wheels with its helpdocs.' && 
	echo ' It'"'"'s also a demo for `Subs` frame which is a simple helper frame in shell (tested in bash & brush) that can trans alias names' && 
	echo ' as function with a helpdocs feature supported.' && 
	echo && 
	echo 'See help:' && 
	echo '- git-deck help' && 
	echo '- git-deck help git-deck' && 
	echo '- git-deck help gd' && 
	echo '- help git-deck' && 
	echo '- help gd' && 
	echo && 
	: ) && 
alias gd=git_decks git-deck=git_decks git-decks=git_decks && git_decks () 
(
	# Libs Subs : && 
	Libs : && 
	
	eval "$(subs frames codes_head)" && 
	
	#. repo_chk shallow . && git fetch --unshallow --all
	#. (repo_chk shallow . echo | _cmnd_tools _std_exec once) && git fetch --unshallow --all
	repo_chk__helper__ () 
	(
		echo && 
		echo '(TODO...)' && 
		echo && 
		: ) && 
	alias rc=repo_chk repo-check=repo_chk repo-chk=repo_chk && repo_chk () 
	(
		eval "$(subs frames codes_head)" && 
		
		## There's an err might happens on mintty which the 'git bash' on windows platform used.
		## Such as: 
		## 0:	xx () ( git rev-parse --is-inside-git-dir | tee >(1>&2 echo XXX) | ( while read x; do echo "$x"; done; : ) )       ; xx  # <-- will happens the ghost line
		## 1:	xx () ( echo git rev-parse --is-inside-git-dir | tee >(1>&2 echo XXX) | ( while read x; do echo "$x"; done; : ) )   ; xx  # <-- will be normal ...
		## 2:	xx () ( git rev-parse --is-inside-git-dir | cat | ( while read x; do echo "$x"; done; : ) )                         ; xx  # <-- will be normal ...
		## 3:	xx () ( git rev-parse --is-inside-git-dir | tee >(1>&2 echo XXX) | ( while read x; do echo "$x"; done; echo YYY ) ) ; xx  # <-- will be normal ...
		## 4:	xx () ( git rev-parse --is-inside-git-dir | tee >(1>&2 echo XXX) | ( cat -; : ) )                                   ; xx  # <-- will be normal ...
		## 0:	xx () ( git rev-parse --is-inside-git-dir | tee >(1>&2 echo XXX) | ( while read x; do echo "$x"; done; : ) )   ; MSYS=enable_pcon=0 xx  # <-- will be normal ...
		## The things I called 'ghost line' here: it will print more blank line before (and maybe also after) the git command's out/err
		##  and after some times `xx` called this situation could disappear !! just like a ghost, 出現然後消失.
		##  and this could only happens on gitbash-in-mintty, open it in "Windows Terminal" won't see that.
		## Reason guess: core of mistake is from ConPTY on Windows (一個伪控制台).
		##  when a 'Win-Natived-Program' like this 'git' working with things like 'tee >( ... )' in mintty,
		##  it will using the ConPTY Adapter, and that mistake might happens here.
		## So if you're using win-gitbash in its mintty window, you can see 'repochk: ...' might having lots of 'ghost lines'
		##  when using this tool (such as during `ASKING_MAXTRY=8 eval "$(gd flow syncs daily . *)"`),
		##  if your version of mintty same with me. But in some other terminal this won't appears.
		
		eval "$(subs kwargs codes_bool SHOW_HINTS yes)" && 
		
		#. gd rc gitdir pure.yph-src/pure.lexicals.git
		alias gitdir=gitdir && gitdir () 
		(
			cd "${1:-.}" && { shift 1 ; :; } && 
			git rev-parse --is-inside-git-dir | 
				tee >( "${__SHOW_HINTS__}" && 1>&2 _cmnd_tools _std_exec once echo repochk: "\`$(pwd)\`" 'is inside gitdir ~' ) | 
				_cmnd_tools _std_exec once "$@" && 
			: ) && 
		
		#. gd rc worktree pure.yph-src/pure.lexicals.git
		alias worktree=worktree && worktree () 
		(
			cd "${1:-.}" && { shift 1 ; :; } && 
			git rev-parse --is-inside-work-tree | 
				tee >( "${__SHOW_HINTS__}" && 1>&2 _cmnd_tools _std_exec once echo repochk: "\`$(pwd)\`" 'is inside worktree ~' ) | 
				_cmnd_tools _std_exec once "$@" && 
			: ) && 
		
		#. gd rc bare pure.yph-src/pure.lexicals.git
		alias bare=bare && bare () 
		(
			cd "${1:-.}" && { shift 1 ; :; } && 
			git rev-parse --is-bare-repository | 
				tee >( "${__SHOW_HINTS__}" && 1>&2 _cmnd_tools _std_exec once echo repochk: "\`$(pwd)\`" 'is bare repository ~' ) | 
				_cmnd_tools _std_exec once "$@" && 
			: ) && 
		
		#. gd rc shallow pure.yph-src/pure.lexicals.git
		alias shallow=shallow && shallow () 
		(
			cd "${1:-.}" && { shift 1 ; :; } && 
			git rev-parse --is-shallow-repository | 
				tee >( "${__SHOW_HINTS__}" && 1>&2 _cmnd_tools _std_exec once echo repochk: "\`$(pwd)\`" 'is shallow repository ~' ) | 
				_cmnd_tools _std_exec once "$@" && 
			: ) && 
		
		: :: && 
		
		eval "$(subs frames codes_tail)" && 
		
		: :: && 
		"$@" && 
		: ) && 
	
	#: ...
	clone_play__helper__ () 
	(
		echo && 
		echo '(TODO...)' && 
		echo && 
		: ) && 
	alias cp=clone_play clone-play=clone_play && clone_play () 
	(
		eval "$(subs frames codes_head)" && 
		
		#: OPTS_CLONE='<git-clone-options>' git-deck cp multi-clone <working-dir> [<local-dir>]:<remote-link> [[<local-dir>]:<remote-link> ...]
		#. OPTS_CLONE=--bare git-deck cp m . mabin.sp-src/mabynogion.spells.git:https://github.com/pure-symbols/mabynogion.spells.git pure.lexi-src/pure.lexicals.git:https://github.com/pure-symbols/pure.lexicals.git
		multi_clone__helper__ () 
		(
			echo && 
			echo '(TODO...)' && 
			echo && 
			: ) && 
		alias m=multi_clone mc=multi_clone multi-clone=multi_clone && multi_clone () 
		(
			local working_dir="$1" && shift && 
			_param_tools params_roll "$@" | 
				WORKING_PATH="${working_dir}" OPTS_CLONE="${OPTS_CLONE}" _multi_clone | 
				cat - && 
			: ) && 
		_multi_clone () 
		(
			cd "${WORKING_PATH:-.}" && 
			while IFS=: read -r -- landing_path remote_link ;
			do 
				echo :: clone_play: executing '`'auto_clone ${OPTS_CLONE} -- "'${remote_link}'" ${landing_path}'`' at "'$(pwd)'" :: && 
				auto_clone ${OPTS_CLONE} -- "${remote_link}" ${landing_path} && 
				:; 
			done && 
			: ) && 
		
		
		#. coll up tree:main tree:dev/fix-1101 tags:v1.0.1 tags:v0.1.0
		#. coll down https://github.com/t8y2/dbx.git --mirror < <(echo tree:main tree:gpui tags:v0.5.98)
		collect__helper__ () 
		(
			echo && 
			echo && 
			: ) && 
		alias coll=collect && collect () 
		(
			eval "$(subs frames codes_head)" && 
			
			#: clone_play collect pick_type <entry-type> [<entry> ...]
			#. bare_play wearwarps . updator clone_play collect pick_type ...
			#. gd cp collect pick_type tree feature/test dev main ...
			#. gd cp collect pick_type tags v1.0.1 v1.0.2 ...
			pick_type__helper__ () 
			(
				echo && 
				echo '独取所需 指需而取亓内 謂之擢' && 
				echo && 
				: ) && 
			alias pt=pick_type pluck-type=pluck_type pick-type=pick_type pluck_type=pick_type && pick_type () 
			(
				case "${1}" 
				in 
					(tree|head|heads|h)    _name='tree'   __type_mark__=heads  __called__='branch'  && shift ;;
					(tags|tag|label|t|l)   _name='tags'   __type_mark__=tags   __called__='tag'     && shift ;;
					(*) 1>&2 echo pick_type: Error: unsupport sub command "'${1}'" '!!' only "'tree/tags'" supported. ; return 12 ;;
				esac && 
				
				for entry in "$@" ;
				do 
					echo :: Fetching the "'${entry}'" as a "${__called__}" from "'origin'" in shallow '(depth 1)' mode ... && 
					shallow_take fetch -- 'origin' "refs/${__type_mark__}/${entry}" && 
					sync_play simple_cleaning now && 
					:; 
				done && 
				
				echo :: pick_type: Done for "${_name}": "$@" && 
				: ) && 
			
			_rollwear_once () 
			(
				{ _cloth="${1}" && shift ; } && 
				_param_tools params_roll "$@" | 
					while IFS=: read -r -- _type _name ;
					do 
						${_cloth} && 
						:; 
					done && 
				: ) && 
			
			_Once_picktype () 
			{
				1>&2 echo :: clone_play: executing '`'"coll pick_type ${_type} ${_name}"'`' at "'$(_cmnd_tools _curr_ellipath)'" :: && 
				pick_type "${_type}" "${_name}" && 
				:;
			} && 
			_Once_treepick () 
			{
				if "$(REPLIES_BARE_STAT=y bare_play wears . upper pick_type "${_type}" "${_name}")" ;
					then bare_play wt a "${_type}" "${_name}" && :;
					else :;
				fi && 
				echo tree pick :: "${_type}" "${_name}" :: once done. && 
				:;
			} && 
			
			alias pm=pick_multi pluck-multi=pluck_multi pick-multi=pick_multi pluck_multi=pick_multi && 
			pick_multi () ( _rollwear_once _Once_picktype "$@" && : ) && 
			
			alias pe=pt_each pt-each=pt_each pt_each=pick_trees pick-trees=pick_trees pluck_trees=pick_trees && 
			pick_trees () ( _rollwear_once _Once_treepick "$@" && : ) && 
			
			alias single-touch=single_touch && single_touch () 
			(
				shallow_take clone --single-branch "$@" && 
				: ) && 
			
			alias fet=up up=upwards && upwards () 
			(
				1>&2 echo :: collect: upwards Working for: "$@" ... && 
				REPLIES_BARE_STAT="$REPLIES_BARE_STAT" bare_play wears . upper pick_multi "$@" && 
				: ) && 
			
			alias upt=upworktrees upwts=upworktrees && upworktrees () 
			(
				case "${1}" 
				in 
				(step|part) 
					shift && 
					echo upt :: "$@" :: Uping in 'choosed (step|part) mode' ... && 
					if "$(REPLIES_BARE_STAT=y upwards "$@")" ; 
					then bare_play wts i "$@" ; else : ; fi && 
					: ;;
				(once|each) 
					shift && 
					echo upt :: "$@" :: Uping in 'choosed (once|each) mode' ... && 
					pick_trees "$@" && 
					: ;;
				(*)
					echo upt :: "$@" :: Uping in 'default (once|each) mode' ... && 
					pick_trees "$@" && 
					: ;;
				esac && 
				echo upt :: "$@" :: Done .. && 
				
				: )
			
			#: steps --- single touch ~> cd & upwards ~> wts - if needed
			#. coll down https://github.com/t8y2/dbx.git --mirror < <(echo each tree:main tree:gpui tags:v0.5.98)
			alias all=down down=downwards && downwards () 
			(
				: 取之 入之 && 
				cd "$(single_touch "$@")" && 
				echo :: collect: downwards Working in dir "'$(_cmnd_tools _curr_ellipath)'" && 
				
				: 天轉 地換
				set -- $(cat -) && 
				
				: 予神 建甲 && 
				upworktrees "$@" && 
				: ) && 
			
			: :: && 
			
			eval "$(subs frames codes_tail)" && 
			
			: :: && 
			"$@" && 
			: ) && 
		
		
		
		#. gd cp shallow_take clone ...
		#. gd cp shallow_take fetch ...
		shallow_take__helper__ () 
		(
			echo && 
			echo && 
			: ) && 
		alias s=shallow_take sh=shallow_take shallow=shallow_take && shallow_take () 
		(
			case "${1}" 
			in 
				(clone)  __sub_cmd__='clone' && shift ;;
				(fetch)  __sub_cmd__='fetch' && shift ;;
				(*) 1>&2 echo shallow_take: Error: unsupported sub command "'${1}'". ; return 117 ;;
			esac && 
			
			1>&2 echo :: clone_play: executing '`'git ${GIT_FLAGS:-} "${__sub_cmd__}" --progress --depth 1 "$@"'`' && 
			eval "$(_cmnd_tools _retry_asking init_codes)" && : 其尝适询 && 
			while ! ( 
				git ${GIT_FLAGS:-} "${__sub_cmd__}" --progress --depth 1 "$@" 2>&1 && 
				case "${__sub_cmd__}" in (fetch) sync_play simple_cleaning now && : ;; esac && 
				: ) ;
			do 
				1>&2 echo tried: "$((++try_shallowget))" for shallow '(depth 1)' "${__sub_cmd__}" && 
				1>&2 eval "$(FD_TTY=9 _cmnd_tools _retry_asking body_codes)" && : 其尝适询 && 
				:; 
			done | 
				tee >(cat 1>&2) | 
				#::	will only out 3 lines (which has "'")
				#;;	 after keep waiting until EOF
				ELLIPSIS_SHOW=x LINES_MAX=3 _ctrl_tools _wait_outs "'" | 
				#::	Just a head -n 1 alternative
				#;;	 but with no SIGPIPE to avoid pipe-broken.
				ELLIPSIS_SHOW=x LINES_MAX=1 _ctrl_tools _wait_outs 'Cloning into' | 
				_param_tools flatten_line params_roll | 
				tail -n 1 | 
				cut -d "'" -f 2 | 
				cat - && 
			# while ! git clone --progress --depth 1 --no-single-branch "$@" ;
			# do 1>&2 echo tried: "$((++try_shallowget))" for shallow '(depth 1)' clone && :; done && 
			: 使其询必曰问之 && 
			: ) 9</dev/tty && 
		
		
		#: git-deck cp auto-clone [<git-clone-options>] -- <remote-link> [<aim-path>]
		#. ASKING_MAXTRY=999 git-deck cp a https://github.com/denoland/deno.git --mirror
		#. ASKING_MAXTRY=999 git-deck cp a https://github.com/osquery/osquery.git --mirror
		auto_clone__helper__ () 
		(
			echo && 
			echo 'Usage:' && 
			echo $'\t' 'git-deck cp auto-clone [<git-clone-options>] -- <remote-link> [<aim-path>]' && 
			echo && 
			echo 'This tool is for when you having a bad internet to your' && 
			echo ' remote repo. It will making a depth=1 shallow clone at the' && 
			echo ' first and then unshallow it, also at the end update it once' && 
			echo ' to make your local repo sync the newest records as far as it could.' && 
			echo ' All of the downloading works can auto-retry while it failed.' && 
			echo && 
			echo 'Demo:' && 
			echo '- git-deck cp auto-clone https://github.com/LibreService/my_rime.git --mirror' && 
			echo '- git-deck cp auto-clone https://github.com/gurecn/YuyanIme.git --mirror' && 
			echo '- git-deck cp auto-clone --mirror -- https://github.com/gurecn/YuyanIme.git yuyan.git' && 
			echo '- git-deck cp auto-clone --mirror -- https://github.com/crynta/terax-ai.git' && 
			echo '- git-deck cp auto-clone -- https://github.com/gopasspw/git-credential-gopass.git ~/gopass-src/git-credential-gopass' && 
			echo && 
			echo 'See help:' && 
			echo '- git-deck help cp auto-clone' && 
			echo '- git-deck help cp ac' && 
			echo '- git-deck cp help ac' && 
			echo && 
			: ) && 
		alias a=auto_clone ac=auto_clone auto-clone=auto_clone && auto_clone () 
		(
			echo :: git cloning in shallow '(depth 1)' mode then unshallow it after the success :: && 
			shallow_take clone --no-single-branch "$@" | while read -r -- out_dir ;
			do 
			(
				echo :: change workdir to "\`${out_dir}\`" from "\`$(pwd)\`" to unshallow fetch :: && 
				cd "${out_dir}" && 
				(
					echo :: unshallowing in "\`$(_cmnd_tools _curr_ellipath)\`" :: && 
					repo_chk shallow . && 
					while ! ( auto_unshallow --all && : ) ;
					do 1>&2 echo tried: "$((++try_unshallow))" for auto unshallow. && :; done && 
					: ) && 
				# (
				# 	echo :: updating in "\`$(_cmnd_tools _curr_ellipath)\`" :: && 
				# 	IS_BARE= sync_play pull_full 'origin' . && 
				# 	: ) && 
				(
					echo :: cleaning in "\`$(pwd)\`" :: && 
					sync_play simple_cleaning now && 
					: ) && 
				echo :: done for repo "\`${out_dir}\`". :: && 
				: ) && 
			break ; done && 
			: ) && 
		
		alias u=auto_unshallow au=auto_unshallow && auto_unshallow () 
		(
			AUTO_UNSHALLOW_DEEPEN="${AUTO_UNSHALLOW_DEEPEN:-65536}" && 
			{
				1>&2 echo unshallowing:: git ${GIT_FLAGS:-} fetch --deepen "$AUTO_UNSHALLOW_DEEPEN" "$@" && 
				while repo_chk shallow . ;
				do 
					git ${GIT_FLAGS:-} fetch --deepen "$AUTO_UNSHALLOW_DEEPEN" "$@" && 
					sync_play simple_cleaning now && 
					:; 
				done && 
				:; 
			} && 
			{
				if repo_chk shallow . ;
				then 
					1>&2 echo unshallowing:: git ${GIT_FLAGS:-} fetch --unshallow "$@" && 
					while 
					! ( 
						sync_play simple_cleaning now && 
						git ${GIT_FLAGS:-} fetch --unshallow "$@" && 
						: ) ;
					do 1>&2 echo tried: "$((++try_unshallow))" for unshallow && :; done && 
					:; 
				else 
					1>&2 echo unshallowing:: :done && 
					:; 
				fi && 
				:; 
			} && 
			: )
		
		: :: && 
		
		eval "$(subs frames codes_tail)" && 
		
		: :: && 
		"$@" && 
		: ) && 
	
	#: ...
	bare_play__helper__ () 
	(
		echo && 
		echo '(TODO...)' && 
		echo && 
		: ) && 
	alias bp=bare_play bare-play=bare_play && bare_play () 
	(
		eval "$(subs frames codes_head)" && 
		
		#. bp wears . upper clone_play shallow_take fetch -- origin refs/heads/dev
		#. bp wears . upper clone_play collect pick_type tree feature/test dev main ...
		alias wears=wearwarps && wearwarps () 
		(
			readonly _wd="${1}" && shift && 
			readonly _cloak="${1}" && shift && 
			
			readonly IS_BARE="$(repo_chk bare "${_wd}" echo)" && 
			eval '
				if "${IS_BARE}" ;
					then ${_cloak} "$@" ;
					else "$@" ;
				fi' "$(subs kwargs choose_bool REPLIES_BARE_STAT n '1>&2' '')" && 
			
			if "$(subs kwargs as_bool REPLIES_BARE_STAT n)" ;
				then echo "${IS_BARE}" ;
				else :;
			fi && 
			: ) && 
		
		
		: "Bare dir in a special named dir like 'name.comments-src' then:" && 
		: "- path of worktree dir from branch like 'name.comments-src/tree/<branch-name>'" && 
		: "- path of worktree dir from tag like 'name.comments-src/tags/<tag-name>'" && 
		
		
		#. git-deck bare-play up
		#. git-deck bare-play up origin
		#. git-deck bare-play up github
		#. git-deck bare-play up disroot
		update__helper__ () 
		(
			echo && 
			echo 'Using for update bare repo. It will detach worktree dir(s)' && 
			echo ' which by branch(es), then remote update and full branches pull if' && 
			echo ' at least one remote you specified, then checkout these worktree dir(s)' && 
			echo ' backing to their branch(es)' && 
			echo && 
			echo "Bare dir here MUST in a special named dir like: 'name.comments-src'. And:" && 
			echo "- path of worktree dir from branch must be like: 'name.comments-src/tree/<branch-name>'" && 
			echo "- path of worktree dir from tag must be like: 'name.comments-src/tags/<tag-name>'" && 
			echo && 
			echo 'Demo:' && 
			echo '- git-deck bare-play up' && 
			echo '- git-deck bare-play up origin' && 
			echo '- git-deck bare-play up github' && 
			echo '- git-deck bare-play up disroot' && 
			echo && 
			echo 'See help:' && 
			echo '- git-deck help bare-play update' && 
			echo '- git-deck help bare-play up' && 
			echo '- git-deck help bp up' && 
			echo '- git-deck bp help up' && 
			echo && 
			: ) && 
		alias up=update && update () 
		(
			_bare_up () 
			(
				while ! ( git ${GIT_FLAGS:-} remote update "$@" && : ) ;
				do 1>&2 echo tried: "$((++try_update))" for remote update && :; done && 
				for _rmt in "$@" ;
				do IS_BARE=y sync_play pull_full "$_rmt" . && :; done && 
				: ) && 
			updator _bare_up "$@" && 
			: ) && 
		
		#. git-deck bare-play upper git remote update
		#. git-deck bare-play upper git remote update origin
		#. git-deck bare-play upper sync_play pull_full disroot .
		updator__helper__ () 
		(
			echo && 
			echo 'Support for update bare repo. It will detach worktree dir(s)' && 
			echo ' which by branch(es), then run command you gives in automatically retrying,' && 
			echo ' then checkout these worktree dir(s) backing to their branch(es)' && 
			echo && 
			echo "Bare dir here MUST in a special named dir like: 'name.comments-src'. And:" && 
			echo "- path of worktree dir from branch must be like: 'name.comments-src/tree/<branch-name>'" && 
			echo "- path of worktree dir from tag must be like: 'name.comments-src/tags/<tag-name>'" && 
			echo && 
			echo 'Demo:' && 
			echo '- git-deck bare-play upper git remote update' && 
			echo '- git-deck bare-play upper git remote update origin' && 
			echo '- git-deck bare-play upper sync_play pull_full disroot .' && 
			echo && 
			echo 'See help:' && 
			echo '- git-deck help bare-play updator' && 
			echo '- git-deck help bare-play upper' && 
			echo '- git-deck help bp upper' && 
			echo '- git-deck bp help upper' && 
			echo && 
			: ) && 
		alias upper=updator && updator () 
		(
			_find_in () 
			(
				_path="${1}" && shift && 
				#: means run find ... just if path exists.
				{ ! ( &>/dev/null cd "$_path" ) || find -- "$_path" "$@" ; } && 
				: ) && 
			
			_find_in ../tree -maxdepth 1 -mindepth 1 -type d | 
				while read -r -- treepath ;
				do 
					echo :: bare_play: updator: executing '`checkout --detach`' in "'${treepath}'" :: && 
					(
						cd "${treepath}" && 
						git checkout --detach && 
						: ) && 
					(1>&2 echo upper: detached "${treepath}") && 
					:; 
				done && 
			
			echo :: bare_play: updator: executing inputed: '`'"$*"'`' :: && 
			while ! ( SKIP_BARE_UPWEAR=y _cmnd_tools _run_identity "$@" || { $(subs kwargs choose_bool SKIP_BARE_TRYLOOP no ':' 'false') ; } && : ) ;
			do 1>&2 echo tried: "$((++try_update))" for '`'"$*"'`' && :; done && 
			1>&2 echo bare_play: updator: updated in "'$(_cmnd_tools _curr_ellipath)'" by executing '`'"$*"'`' && 
			
			_find_in ../tree -maxdepth 1 -mindepth 1 -type d | 
				while read -r -- treepath ; 
				do 
					_branch="$(basename "${treepath}")" && 
					echo :: bare_play: updator: executing '`checkout '"$_branch"'`' in "'${treepath}'" :: && 
					(
						cd -- "${treepath}" && 
						git checkout "$_branch" && 
						: ) && 
					(1>&2 echo upper: checkouted "${treepath}" as "$_branch") && 
					:; 
				done && 
			: ) && 
		
		#. git-deck bp wts init tree:master tags:v1.0.1 ...
		#. git-deck bp wts drop tree:master tags:v1.0.1 ...
		#. (cd deno.git && git-deck bp wts i tree:main tags:v2.9.2)
		#. (cd deno.git && git-deck bp wts x tree:main tags:v2.9.2)
		#. (cd osquery.git && git-deck bp wts i tree:master tags:5.23.1)
		#. (cd osquery.git && git-deck bp wts x tree:master tags:5.23.1)
		#. (cd dbx.db-clients.wui-src/dbx.git && git-deck bp wts i tree:gpui tree:dev/test-vapor tags:v0.5.95)
		#. (cd dbx.db-clients.wui-src/dbx.git && git-deck bp wts u tree:gpui tree:dev/test-vapor tags:v0.5.95)
		alias wts=worktrees && worktrees () 
		(
			case "$1" 
			in 
				(i|in|init)  __cmd_sub__=add   && shift ;;
				(x|rm|drop)  __cmd_sub__=rm    && shift ;;
				# (u|up|uppe)  __cmd_sub__=uppe  && shift ;;
				(*) 1>&2 echo Unknown sub cmd in worktrees: "'$1'" ; return 16 ;;
			esac && 
			
			_param_tools params_roll "$@" | while IFS=: read -r -- _type _name ;
			do 
				echo :: bare_play: executing '`'"CHOOSE_MODE='${CHOOSE_MODE:-Only}' git-decks bp worktree ${__cmd_sub__} $_type $_name"'`' at "'$(pwd)'" :: && 
				CHOOSE_MODE="${CHOOSE_MODE:-Only}" worktree "${__cmd_sub__}" "$_type" "$_name" && 
				:; 
			done && 
			
			# eval "$(subs frames codes_head)" && 
			# 
			# alias i=init in=init && init () 
			# (
			# 	_param_tools params_roll "$@" | _init && 
			# 	: ) && 
			# _init () 
			# (
			# 	while IFS=: read -r -- _type _name ;
			# 	do CHOOSE_MODE="${CHOOSE_MODE:-Only}" worktree add "${_type}" "${_name}" && :; done && 
			# 	: ) && 
			# 
			# alias x=drop rm=drop && drop () 
			# (
			# 	_param_tools params_roll "$@" | _drop && 
			# 	: ) && 
			# _drop () 
			# (
			# 	while IFS=: read -r -- _type _name ;
			# 	do CHOOSE_MODE="${CHOOSE_MODE:-Only}" worktree rm "${_type}" "${_name}" && :; done && 
			# 	: ) && 
			# 
			# : :: && 
			# 
			# eval "$(subs frames codes_tail)" && 
			# 
			# : :: && 
			# "$@" && 
			: ) && 
		
		#. git-deck bare-play worktree add tree master
		#. git-deck bare-play worktree rm tree master
		#. git-deck bare-play worktree add tags v1.0.1
		#. git-deck bare-play worktree rm tags v1.0.1
		worktree__helper__ () 
		(
			echo && 
			echo 'Using for create/delete worktree(s) of bare repo. It will' && 
			echo ' search from branches/tags then run worktree add/remove to those object(s)' && 
			echo && 
			echo "Bare dir here MUST in a special named dir like: 'name.comments-src', then:" && 
			echo "- the path of worktree dir from branch will be like: 'name.comments-src/tree/<branch-name>'" && 
			echo "- the path of worktree dir from tag will be like: 'name.comments-src/tags/<tag-name>'" && 
			echo && 
			echo 'Demo:' && 
			echo '- git-deck bare-play worktree add tree master' && 
			echo '- git-deck bare-play worktree rm tree master' && 
			echo '- git-deck bare-play worktree add tags v1.0.1' && 
			echo '- git-deck bare-play worktree rm tags v1.0.1' && 
			echo '- git-deck bare-play wt a tags v1.16.1' && 
			echo '- git-deck bare-play wt a tree master' && 
			echo && 
			echo 'See help:' && 
			echo '- git-deck help bare-play worktree' && 
			echo '- git-deck help bare-play wt' && 
			echo '- git-deck help bp wt' && 
			echo '- git-deck bp help wt' && 
			echo && 
			: ) && 
		alias wt=worktree && worktree () 
		(
			case "$1" 
			in 
				(add|a|create|c|load|+)    __name__=add  __cmd_a__=add     && shift ;;
				(rm|remove|del|d|drop|x)   __name__=del  __cmd_a__=remove  && shift ;;
				# (u|up|upgrade|uppe|++)     __name__=upp  __cmd_a__=add     && shift ;;
				(*) 1>&2 echo worktree: Unknown sub cmd a: "'$1'" ; return 16 ;;
			esac && 
			
			case "$1" 
			in 
				(tags)    __called__=tag     __entrytype__=tags  __refstype__=tags   && shift ;;
				(tree)    __called__=branch  __entrytype__=tree  __refstype__=heads  && shift ;;
				(*) 1>&2 echo worktree: Unknown sub cmd b: "'$1'" ; return 16 ;;
			esac && 
			
			case "${CHOOSE_MODE:-${CHOOSER:-Only}}" 
			in 
				(Only|O|o|only)  __chooser_name__=Only && __chooser () ( IN="${_name_input}" awk -- 'BEGIN { a = ENVIRON["IN"] } $0 == a' && : )  ;;
				(All|A|a|all)    __chooser_name__=All  && __chooser () ( cat - && : )  ;;
				(as|AS)          __chooser_name__=AS   && __chooser () ( awk -- "/${CHOOSE_AS:-}/" && : )  ;;
				(*) 1>&2 echo worktree: Unknown select for CHOOSER: "${CHOOSER}" '-- Must be Only/All/AS.' ; return 17 ;;
			esac && 
			
			return $( 
			{ shopt -u -q -- extglob || 1>&2 echo Fail: cmd: '`shopt -u -q -- extglob`' ; } && 
			: 此乃使下 $_entry_mark ${__n_ctrl__:-${_entry_mark}} 之如同原样 && 
			{
				_name_input="$1" && shift && 
				{
					1>&2 echo worktree: Working for: "${__name__}" "${__called__}" "${_name_input}" && 
					case "$__name__" 
					in 
					# (upp) 
					# 	: 此处退出码最终一定是零 但可能不返回东西 && 
					# 	while ! git ls-remote -- origin "refs/${__refstype__}"/"${_name_input}" > >(
					# 		awk -v FS="refs/${__refstype__}/" -- '{ print $2 }') ;
					# 	do :; done && 
					# 	: ;;
					(*) 
						: 此处可能退出码非零 && 
						git "${__called__}" --format='%(refname:short)' --no-column --contains "$_name_input" && 
						: ;;
					esac || 
						{ _ret=$? ; echo $_ret 1>&6 ; return $_ret ; } ;
				} | 
					FD_TEE=2 _ctrl_tools _wait_tee awk -- '
						{ print "-",$0 } 
						BEGIN { 
							OFS = "\t" ; 
							print "Contained '"${__called__}"': " }
						' | 
					# tee >( | ELLIPSIS_SHOW=y LINES_MAX=128 _ctrl_tools _wait_outs 1>&2) | 
					__chooser | # ELLIPSIS_SHOW=x LINES_MAX="$__choose_max" _ctrl_tools _wait_outs | 
					FD_TEE=2 _ctrl_tools _wait_tee awk -- '
						{ print "-",$0 } 
						BEGIN { 
							OFS = "\t" ; 
							print "Choosed '"${__called__}"' (choose mode: '"${__chooser_name__}"'): " }
						' | 
					# tee >( | ELLIPSIS_SHOW=x LINES_MAX="$__choose_max" _ctrl_tools _wait_outs 1>&2) | 
					{
						while read -r -- _entry_mark ;
						do 
							{ test -n "$_entry_mark" || { 1>&2 echo No entry to work for inputed "'${_name_input}'". ; return 19 ; } ; } && 
							
							case "$__name__" 
							in 
							(add) 
								: && 
								unset -v -- __n_ctrl__ && 
								: ;;
							(del) 
								: && 
								__n_ctrl__=' ' && 
								: ;;
							# (upp) 
							# 	updator clone_play collect pick_type "${__entrytype__}" "${_entry_mark}" && 
							# 	unset -v -- __n_ctrl__ && 
							# 	: ;;
							esac && 
							
							echo :: bare_play: executing: worktree "${__cmd_a__}" "../${__entrytype__}/$_entry_mark" ${__n_ctrl__:-${_entry_mark}} "$@" :: && 
							git worktree "${__cmd_a__}" ../"${__entrytype__}"/$_entry_mark ${__n_ctrl__:-${_entry_mark}} "$@" && 
							
							{ ls -d -- ../"${__entrytype__}"/* || ls ../"${__entrytype__}" || ls -d -- ../* ; } && 
							:; 
						done || 
						echo $? 1>&6 ;
					} | 
					cat - 1>&7 && 
				:;
			} 6>&1 && : ) && 
			: ) 7>&1 && 
		
		: :: && 
		
		eval "$(subs frames codes_tail)" && 
		
		: :: && 
		case "$1" in (wears|wearwarps) "$@" ; return $? ;; esac && 
		{ repo_chk bare . || return 4 ; } && 
		
		: :: && 
		"$@" && 
		: ) && 
	
	#: ...
	sync_play__helper__ () 
	(
		echo && 
		echo '(TODO...)' && 
		echo && 
		: ) && 
	alias sp=sync_play sync-play=sync_play && sync_play () 
	(
		eval "$(subs frames codes_head)" && 
		
		#: git-deck sp remotes add <dir-path> <name>:<URL> [<name>:<URL> ...]
		#: git-deck sp remotes rn <dir-path> <name-old>:<name-new> [<name-old>:<name-new> ...]
		#: git-deck sp remotes rm <dir-path> <name> [<name> ...]
		alias rmts=remotes && remotes () 
		(
			case "$1" 
			in 
				(a|add|+)      __cmd_sub__=add     && shift ;;
				(rn|rename|r)  __cmd_sub__=rename  && shift ;;
				(rm|remove|x)  __cmd_sub__=remove  && shift ;;
				(*) 1>&2 echo remotes: Unknown sub cmd: "'$1'" ; return 16 ;;
			esac && 
			
			_dir_path="${1:-.}" && shift && 
			OPTS_REMOTE="${OPTS_REMOTE:-}" && 
			
			cd "$_dir_path" && 
			
			_param_tools params_roll "$@" | while IFS=: read -r -- a b ;
			do 
				echo :: sync_play: executing '`'"git remote ${__cmd_sub__} $OPTS_REMOTE -- ${a} ${b}"'`' at "'$(pwd)'" :: && 
				git remote "${__cmd_sub__}" $OPTS_REMOTE -- ${a} ${b} && 
				:; 
			done && 
			(
				echo ::: Current Remotes Show ::: && 
				git remote --verbose show && 
				: ) && 
			# git remote --verbose show | awk -- 'BEGIN { print "::: Current Remotes Show :::" } NR' && 
			echo && 
			: ) && 
		
		
		#: git-deck sp all-sync [<workspace> ...]
		#::	workspace: means the prefix in full name of a repo
		#..	 like it in so many hubs -- <workspace>/<reponame>. In generally
		#;;	 a 'workspace' can be the id-name of a(n) user or org.
		all_sync__helper__ () 
		(
			echo && 
			echo 'Usage:' && 
			echo $'\t' 'git-deck sp all-sync [<workspace> ...]' && 
			echo && 
			echo '... (TODO) ...' && 
			echo && 
			echo 'Demo:' && 
			echo '- git-deck sp all-sync *  # in a dir has only workspace dirs.' && 
			echo '- ASKING_MAXTRY=9 git-deck sp all-sync *  # To taking control if net is not very good.' && 
			echo && 
			echo '... (TODO) ...' && 
			echo && 
			: ) && 
		#: git-deck sp all-sync [<superdir-gitdir> ...]
		#. git-deck sp all-sync pure.yph-src
		#. git-deck sp all-sync *
		alias all-sync=all_sync && all_sync () 
		(
			_param_tools params_roll "${@:-.}" | _all_sync && 
			: ) && 
		
		_all_sync () 
		(
			while read -r -- workspace ;
			do 
				ls -1 -d -- "${workspace}"/* | while read -r -- gitpath ;
				do 
					SKIP_BASEUP=y all_pull "${gitpath}" && 
					SKIP_BASEUP=y all_push "${gitpath}" && 
					:; 
				done && 
				:; 
			done && 
			: ) && 
		
		
		alias rmt=remote && remote () 
		(
			has () 
			(
				for rmt in "$@" ;
				do 
					if git config --get "remote.${rmt}.url" > >(
						1>&2 awk -v rmt="'${rmt}'" -v show=existed: -- '{ print show,rmt,$0 }' && 
						: ) ;
						then echo "${rmt}" ;
						else { 1>&2 echo not found: "'${rmt}'" '<undefined>' ; return 59 ; } ;
					fi && 
					:; 
				done && 
				: ) && 
			
			_chkhas_codes () 
			(
				_emb_name="${1:-CHECK_REMOTE_EXISTS}" && 
				echo '
					eval "$(subs kwargs codes_bool '"$_emb_name"' y)" && 
					if "$__'"$_emb_name"'__" ;
						then { has "$@" 1>/dev//null || return $? ; } ;
						else : ;
					fi && 
					: ' && 
				: ) && 
			
			#: [LIST_WITH_LOCAL=<y|N>] list_heads [<remote> ...]
			#. gd sp rmt list_heads gh
			#. gd sp rmt list_heads origin
			#. gd sp rmt list_heads gh cb
			#. LIST_WITH_LOCAL=y gd sp rmt list_heads origin
			#. LIST_WITH_LOCAL=y gd sp rmt list_heads gh cb
			list_heads () 
			(
				# { set -o pipefail -e || :; } && 
				eval "$(_chkhas_codes CHECK_REMOTE_EXISTS)" && 
				for rmt in "$@" ;
				do 
					: 各支所執 && 
					eval "$(_cmnd_tools _retry_asking init_codes)" && : 此尝适询 && 
					1>&2 echo working: list heads from remote "'${rmt}'" for "'$(_cmnd_tools _curr_dir .)'" && 
					while ! git ${GIT_FLAGS:-} ls-remote -- "${rmt}" 'refs/heads/*' ;
					do 
						1>&2 echo fail: "$((++_retried_ls_remote))" retried ls remote "'${rmt}'" && 
						1>&2 eval "$(FD_TTY=9 _cmnd_tools _retry_asking body_codes)" && 
						:; 
					done | 
						awk -- '
							{ ref = $2; oid = $1; print oid,from,ref }
							BEGIN { OFS = "\t"; from = "'"${rmt}"'" }' | 
						cat - && 
					:; 
				done && 
				if eval "$(subs kwargs codes_bool LIST_WITH_LOCAL no)" '&&' '$__LIST_WITH_LOCAL__' ;
					then git for-each-ref --format=$'%(objectname)\t.local\t%(refname)' -- 'refs/heads/*' ;
					else : ;
				fi && 
				: && 
				: ) 9</dev/tty && 
			
			#: corresp_local [<remote> ...]
			corresp_local () 
			(
				eval "$(_chkhas_codes CHECK_REMOTE_EXISTS)" && 
				for rmt in "$@" ;
				do 
					join -t $'\t' -1 3 -2 3 -o '0,2.1,1.1' -a 1 -a 2 -e '_' -- <(
						CHECK_REMOTE_EXISTS=x LIST_WITH_LOCAL=y list_heads | sort -k 3 -t $'\t') <(
						CHECK_REMOTE_EXISTS=x list_heads "${rmt}" | sort -k 3 -t $'\t') | 
						awk -- '
							{ print from, $0 }
							BEGIN { OFS = "\t"; from = "'"${rmt}"'" }' | 
						cat - && 
					:;
				done && 
				: ) && 
			
			#: remote necessity check <pull|push> [<remote> ...] | rmt necessity apply <remote>
			#: remote necessity verific <remote> <pull|push>
			#. gd sp remote necessity verific origin pull ; echo ~~~ $?
			#. gd sp remote necessity verific origin push ; echo ~~~ $?
			necessity () 
			(
				verific () 
				(
					local remote="$1" && { shift || { 1>&2 echo Error: need to specify remote in param-1 ; return 26 ; } ; } && 
					local trmode="$1" && { shift || { 1>&2 echo Error: need to specify 'pull|push' in param-2 ; return 26 ; } ; } && 
					
					echo ::: chking: verificing the necessity of remote "'${remote}'" for "*${trmode}ing*" works.
					return $(
					shopt -u -q -- extglob ;
					{
						{ check "${trmode}" "${remote}" ; } | 
							{ apply "${remote}" || echo $? 1>&6 ; } | 
							cat - 1>&7 && 
						:;
					} 6>&1 && : ) && 
					: ) 7>&1 && 
				
				check () 
				(
					case "$(echo "${1}" | tr -- '[:upper:]' '[:lower:]')" 
					in 
						(pull)   __sub_mark__=pull  && shift ;; 
						(push)   __sub_mark__=push  && shift ;; 
						(*) 1>&2 echo necessity: check: Unknown sub cmd "'$1'" '(only support pull|push).' ; return 16 ;;
					esac && 
					
					_esc_codes () 
					#: 止退提示
					(
						echo '
							{ 
								{ _rsc='"${1:-\$?}"' ; echo "$_rmt" "$_rsc" ; } ; 
								{ _capt_by='"${2:-}"' ; } ;
								{ 1>&2 HEAD_HINT=capt var_shower _capt_by _rsc _rmt ref_path ; break ; } ; 
							}' && 
						: ) && 
					_cnt_codes () 
					#: 繼進提示
					(
						echo '
							{ 
								{ _rsc='"${1:-\$?}"' ; } ; 
								{ _pass_by='"${2:-}"' ; } ;
								{ 1>&2 HEAD_HINT=pass var_shower _pass_by _rsc _rmt ref_path ; continue ; } ; 
							}' && 
						: ) && 
					
					var_shower () 
					(
						_var_codes () 
						(
							for x in "$@" ;
							do echo '"'"${x}":'${'"${x}"'}''"' ; done | 
								pr -s --columns "$#" -t -- - | 
								awk -v OFS='\t' -- '{ print "echo", $0 }' | 
								cat - && 
							: ) && 
						
						eval "$(_var_codes "$@")" | 
							awk -v OFS='\t' -- '{ $NF = $NF; print "'"${HEAD_HINT:-chking}"':",$0 }' | 
							awk -F : -v OFS=': ' -- '{ $NF = $NF; print }' | 
							cat - && 
						: ) && 
					
					check_ancestor () 
					#. 👇 git merge-base --is-ancestor "${hash_remote}" "${hash_local}"
					#. 💨 check_ancestor remote "${ref_path}" "${hash_local}" "${_rmt}" "${hash_remote}"
					#. 👇 git merge-base --is-ancestor "${hash_local}" "${hash_remote}"
					#. 💨 check_ancestor local "${ref_path}" "${hash_local}" "${_rmt}" "${hash_remote}"
					(
						case "$(echo "${1}" | tr -- '[:upper:]' '[:lower:]')" 
						in 
							(remote) local  __sub_mark__=remote  && shift ;; 
							(local)  local  __sub_mark__=local   && shift ;; 
							(*) 1>&2 echo necessity: check: :check_ancestor: Unknown sub cmd "'$1'" '(only support remote|local).' ; return 16 ;;
						esac && 
						
						local ref_path="${1}" && shift 1 && 
						local hash_local="${1}" && shift 1 && 
						local remote_name="${1}" && shift 1 && 
						local hash_remote="${1}" && shift 1 && 
						
						_subcheck_ancestor () 
						(
							{ GIT_DIR_ABS="$(cd "$(git rev-parse --git-common-dir)" && pwd -P)" || exit 11 ; } && 
							1>&2 echo necessity: check: :check_ancestor: :_subway: git-dir-abs using: "'${GIT_DIR_ABS}'" && 
							#. _2base %2F "$(pwd)" | perl -MURI::Escape -lne 'print uri_unescape($_)' #==> _2base / "$(pwd)"
							#. _2base / "$(pwd)" | perl -MURI::Escape -lne 'print uri_escape($_)'    #==> _2base %2F "$(pwd)"
							_2base () ( sp="${1:-%2F}" && shift && for x in "$@" ; do echo "$(basename "$(dirname "${x}")")${sp}$(basename "${x}")" ; done ) && 
							{ TMP_REPO="$(mktemp -d -p "${GIT_DIR_ABS}/../.." ".tmp_subcheck_ancestor%0A$(_2base %2F "${GIT_DIR_ABS}")%0A-XXXXXX")" || exit 10 ; } && 
							1>&2 echo necessity: check: :check_ancestor: :_subway: tmp-repo using: "'${TMP_REPO}'" && 
							{ trap 'rm -rf "${TMP_REPO}"' EXIT ; } && 
							: && 
							{ git init --bare -q "${TMP_REPO}" || exit 19 ; } && 
							#:: 下邊 Git 解析 alternates 的相对路径是相对于 ${TMP_REPO}/objects（不是仓库根），所以要多一個 .. 。
							{ echo "../../$(_2base / "${GIT_DIR_ABS}")/objects" > "${TMP_REPO}/objects/info/alternates" || exit 17 ; } && 
							{
								git ${GIT_FLAGS:-} -C "${TMP_REPO}" fetch --filter=tree:0 --no-tags -q "$(git remote get-url "${remote_name}")" "${ref_path}" || 
								git ${GIT_FLAGS:-} -C "${TMP_REPO}" fetch --filter=blob:none --no-tags -q "$(git remote get-url "${remote_name}")" "${ref_path}" && 
								:; 
							} && 
							1>&2 echo necessity: check: :check_ancestor: :_subway: pre chking by '`git -C '"'${TMP_REPO}'"' cat-file -e '"'${hash_local}^{commit}'"'`' && 
							git -C "${TMP_REPO}" cat-file -e "${hash_local}^{commit}" && 
							1>&2 echo necessity: check: :check_ancestor: :_subway: pre chking by '`git -C '"'${TMP_REPO}'"' cat-file -e '"'${hash_remote}^{commit}'"'`' && 
							git -C "${TMP_REPO}" cat-file -e "${hash_remote}^{commit}" && 
							case "$__sub_mark__" 
							in 
								(remote)  git -C "${TMP_REPO}" merge-base --is-ancestor "${hash_remote}" "${hash_local}" && : ;;
								(local)   git -C "${TMP_REPO}" merge-base --is-ancestor "${hash_local}" "${hash_remote}" && : ;;
								(*) 1>&2 echo :subcheck_ancestor: '**CANNOT_COME_HERE**' necessity: check: Unknown sub cmd "'$__sub_mark__'" '(only support remote|local).' ; exit 666 ;;
							esac && 
							: ) && 
						
						1>&2 echo necessity: check: :check_ancestor: pre chking by '`git -C . cat-file -e '"'${hash_remote}^{commit}'"'`' && 
						if git -C . cat-file -e "${hash_remote}^{commit}" ;
						then 
							case "$__sub_mark__" 
							in 
								(remote)  git -C . merge-base --is-ancestor "${hash_remote}" "${hash_local}" && : ;;
								(local)   git -C . merge-base --is-ancestor "${hash_local}" "${hash_remote}" && : ;;
								(*) 1>&2 echo :check_ancestor: '**CANNOT_COME_HERE**' necessity: check: Unknown sub cmd "'$__sub_mark__'" '(only support remote|local).' ; exit 666 ;;
							esac && 
							:; 
						else 
							_subcheck_ancestor && 
							:; 
						fi && 
						: ) && 
					
					#: has "$@"
					eval "$(_chkhas_codes CHECK_REMOTE_EXISTS)" && 
					
					for rmt in "$@" ;
					do 
						CHECK_REMOTE_EXISTS=x corresp_local "${rmt}" | while read -r -- _rmt ref_path hash_remote hash_local ;
						do 
							1>&2 var_shower _rmt ref_path hash_remote hash_local && 
							: 为头者过 同者过 && 
							{ 1>&2 test "$ref_path" != HEAD || eval "$(_cnt_codes $? EVN_HEADING.REF_MARK)" ; } && 
							{ 1>&2 test "${hash_local}" != "${hash_remote}" || eval "$(_cnt_codes $? EVN_EQUAL.BOTH_HASH)" ; } && 
							: 取者 此不空 須遠为先或空而此为后者 可过 否則留作业之 && 
							: 去者 遠不空 須此为先或空而遠为后者 可过 否則留作业之 && 
							case "$__sub_mark__" 
							in 
								(pull) 
									{ 1>&2 test -n "${hash_remote}" || eval "$(_cnt_codes $? ERR_BLAK.RMT_HASH)" ; } && 
									{ 1>&2 test "${hash_remote}" != '_' || eval "$(_cnt_codes $? ODD_NONE.RMT_HASH)" ; } && 
									{ 1>&2 test -n "${hash_local}" || eval "$(_esc_codes $? @@@ERR_BLAK.LCO_HASH)" ; } && 
									{ 1>&2 test "${hash_local}" != '_' || eval "$(_esc_codes $? @@@ODD_NONE.LCO_HASH)" ; } && 
									#; { 1>&2 git merge-base --is-ancestor "${hash_remote}" "${hash_local}" || eval "$(_esc_codes $? @@@ODD_LATE.LCO_HASH)" ; } && 
									{ 1>&2 check_ancestor remote "${ref_path}" "${hash_local}" "${_rmt}" "${hash_remote}" || eval "$(_esc_codes $? @@@ODD_LATE.LCO_HASH)" ; } && 
									{ 1>&2 false || eval "$(_cnt_codes $? ODD_FFRES.LCO_HASH)" ; } && 
									: ;; 
								(push) 
									{ 1>&2 test -n "${hash_local}" || eval "$(_cnt_codes $? ERR_BLAK.LCO_HASH)" ; } && 
									{ 1>&2 test "${hash_local}" != '_' || eval "$(_cnt_codes $? ODD_NONE.LCO_HASH)" ; } && 
									{ 1>&2 test -n "${hash_remote}" || eval "$(_esc_codes $? @@@ERR_BLAK.RMT_HASH)" ; } && 
									{ 1>&2 test "${hash_remote}" != '_' || eval "$(_esc_codes $? @@@ODD_NONE.RMT_HASH)" ; } && 
									#; { 1>&2 git merge-base --is-ancestor "${hash_local}" "${hash_remote}" || eval "$(_esc_codes $? @@@ODD_LATE.RMT_HASH)" ; } && 
									{ 1>&2 check_ancestor local "${ref_path}" "${hash_local}" "${_rmt}" "${hash_remote}" || eval "$(_esc_codes $? @@@ODD_LATE.RMT_HASH)" ; } && 
									{ 1>&2 false || eval "$(_cnt_codes $? ODD_FFRES.RMT_HASH)" ; } && 
									: ;; 
							esac && 
							:; 
						done && 
						:; 
					done && 
					: ) && 
				
				apply () 
				(
					local rmt="${1}" && 
					{ shift || { 1>&2 echo Error: must input a remote name to param-1. ; return 26 ; } ; } && 
					while read -r -- remote_name return_code ;
					do 
						if test "${remote_name}" = "${rmt}" ;
							then return "${return_code}" ;
							else : ;
						fi && 
						:; 
					done && 
					: ) && 
				
				: :: && 
				"$@" && 
				: ) && 
			
			: :: && 
			"$@" && 
			: ) && 
		
		#: Pushing full to a remote.
		#: push_full <git-remote> <git-dir>
		#. push_full "${git_remote}" "${gitdir}"
		#. push_full "${git_remote}" . && 
		#. git-deck sp push-full dr .
		alias push-full=push_full && push_full () 
		(
			local _git_remote="${1:-}" && shift && 
			local _gitdir="${1:-.}" && { shift ; :; } && 
			cd "${_gitdir}" && 
			# local _symbref_head="$(git symbolic-ref -- HEAD)" && 
			if test -z "${IS_BARE:-}" ;
				then local IS_BARE="$(repo_chk bare . echo)" ;
				else local IS_BARE="${IS_BARE:-}" ;
			fi && 
			eval "$(_cmnd_tools _retry_asking init_codes)" && : 此尝适询 && 
			echo working: push to remote "'${_git_remote}'" for "'$(_cmnd_tools _curr_dir .)'" && 
			while 
			! { 
			if ! "${IS_BARE}" && : 其令选行 ;
				then git ${GIT_FLAGS:-} push "$@" --branches -- "${_git_remote}" ;
				else git ${GIT_FLAGS:-} push "$@" -- "${_git_remote}" 'refs/heads/*:refs/heads/*' ;
			fi || 
				remote necessity verific "${_git_remote}" push && 
			:; } ;
			do 
				: 此下 乃复试探 有询 && 
				: 曰回显 && 
				1>&2 echo tried: "$((++try_push))" for '`'"$(if ! "${IS_BARE}" && : 其显选出 ;
					then echo git ${GIT_FLAGS:-} "push $* --branches -- ${_git_remote}" ;
					else echo git ${GIT_FLAGS:-} "push $* -- ${_git_remote} 'refs/heads/*:refs/heads/*'" ;
				fi)"'`' in "'$(_cmnd_tools _curr_dir .)'" && 
				: 尝适询 && 
				eval "$(FD_TTY=9 _cmnd_tools _retry_asking body_codes)" && 
				:; 
			done && 
			echo && 
			: 使其询必曰问之 && 
			: ) 9</dev/tty && 
		
		#: Pulling full from a remote.
		#: pull_full <git-remote> <git-dir>
		#. pull_full "${git_remote}" "${gitdir}"
		#. pull_full "${git_remote}" . && 
		#. git-deck sp pull-full dr .
		alias pull-full=pull_full && pull_full () 
		(
			local _git_remote="${1:-}" && shift && 
			local _gitdir="${1:-.}" && { shift ; :; } && 
			cd "${_gitdir}" && 
			local _symbref_head="$(git symbolic-ref -- HEAD)" && 
			if test -z "${IS_BARE:-}" ;
				then local IS_BARE="$(repo_chk bare . echo)" ;
				else local IS_BARE="${IS_BARE:-}" ;
			fi && 
			eval "$(_cmnd_tools _retry_asking init_codes)" && : 此尝适询 && 
			echo working: pull from remote "'${_git_remote}'" for "'$(_cmnd_tools _curr_dir .)'" && 
			
			while 
			! { 
			if ! "${IS_BARE}" && : 其令选行 ;
				then git ${GIT_FLAGS:-} fetch "$@" -- "${_git_remote}" 'refs/heads/*:refs/heads/*' '^'"${_symbref_head}" ;
				else SKIP_BARE_TRYLOOP=y $(
					subs kwargs choose_bool SKIP_BARE_UPWEAR no '_cmnd_tools _run_identity' 'bare_play updator' && 
					: ) git ${GIT_FLAGS:-} fetch "$@" -- "${_git_remote}" 'refs/heads/*:refs/heads/*' ;
			fi || 
				remote necessity verific "${_git_remote}" pull && 
			:; } ;
			do 
				: 此下 乃复试探 有询 && 
				: 曰回显 && 
				1>&2 echo tried: "$((++try_pull))" for '`'"$(if ! "${IS_BARE}" && : 其显选出 ;
					then echo git ${GIT_FLAGS:-} "fetch $* -- ${_git_remote} 'refs/heads/*:refs/heads/*' '^${_symbref_head}'" ;
					else echo git ${GIT_FLAGS:-} "fetch $* -- ${_git_remote} 'refs/heads/*:refs/heads/*'" ;
				fi)"'`' in "'$(_cmnd_tools _curr_dir .)'" && 
				: 尝适询 && 
				eval "$(FD_TTY=9 _cmnd_tools _retry_asking body_codes)" && 
				:; 
			done && 
			: 使其询必曰问之 && 
			: ) 9</dev/tty && 
		
		#: git-deck sp all-push [<git-dir> ...]
		#. git-deck sp all-push pure.yph-src/pure.lexicals.git
		#. SKIP_BASEUP=y git-deck sp all-push pure.yph-src/pure.lexicals.git
		#. GIT_FLAGS='-c http.proxy=http://127.0.0.1:7897' SKIP_BASEUP=y git-deck sp all-push pure.yph-src/pure.lexicals.git
		alias all-push=all_push && all_push () 
		(
			echo :: pushing to remotes in: "${@:-.}" :: && 
			_param_tools params_roll "${@:-.}" | _all_push ${GITPUSH_FLAGS:--v} && 
			: ) && 
		
		_all_push () 
		(
			: Push to all remotes ...
			while read -r -- gitdir ;
			do 
				(
					repo_chk worktree "${gitdir}" || 
					repo_chk gitdir "${gitdir}" && 
					: ) && 
				local checked_bare="$(repo_chk bare "${gitdir}" echo)" && 
				if eval "$(subs kwargs codes_bool SKIP_BASEUP no)" '&&' '${__SKIP_BASEUP__}' ;
					then : ; 
					else SHOW_MORE_HINTS=no IS_BARE="$checked_bare" base_upgrade "${gitdir}" ; 
				fi && 
				(
					cd "${gitdir}" && 
					echo :: pushing all remotes in "'${gitdir}'" :: && 
					git remote | while read -r -- git_remote ;
					do 
						push_full "${git_remote}" . "$@" && 
						:; 
					done && 
					echo :: pushed all remotes in "'${gitdir}'" :: && 
					: ) && 
				:; 
			done && 
			: ) && 
		
		#: git-deck sp all-pull [<git-dir> ...]
		alias all-pull=all_pull && all_pull () 
		(
			echo :: pulling from remotes in: "${@:-.}" :: && 
			_param_tools params_roll "${@:-.}" | _all_pull ${GITPULL_FLAGS:--v} && 
			: ) && 
		
		_all_pull () 
		(
			: Pull from all remotes ...
			while read -r -- gitdir ;
			do 
				(
					repo_chk worktree "${gitdir}" || 
					repo_chk gitdir "${gitdir}" && 
					: ) && 
				local checked_bare="$(repo_chk bare "${gitdir}" echo)" && 
				if eval "$(subs kwargs codes_bool SKIP_BASEUP no)" '&&' '${__SKIP_BASEUP__}' ;
					then : ; 
					else SHOW_MORE_HINTS=no IS_BARE="$checked_bare" base_upgrade "${gitdir}" ; 
				fi && 
				(
					cd "${gitdir}" && 
					echo :: pulling all remotes in "'${gitdir}'" :: && 
					git remote | while read -r -- git_remote ;
					do 
						pull_full "${git_remote}" . "$@" && 
						:; 
					done && 
					echo :: pulled all remotes in "'${gitdir}'" :: && 
					: ) && 
				:; 
			done && 
			: ) && 
		
		
		#: git-deck sp base-upgrade [<gitdir-path> ...]
		#: base_upgrade [<gitdir-path> ...]
		#: IS_BARE=true base_upgrade [<gitdir-path> ...]
		#: SHOW_MORE_HINTS=n IS_BARE=y base_upgrade [<gitdir-path> ...]
		alias up=base_upgrade base-upgrade=base_upgrade && base_upgrade () 
		(
			_param_tools params_roll "${@:-.}" | IS_BARE="${IS_BARE:-}" _base_upgrade && 
			: ) && 
		
		_base_upgrade () 
		(
			while read -r -- gitdir ;
			do 
				(
					SHOW_HINTS="${SHOW_MORE_HINTS:-y}" repo_chk worktree "${gitdir}" || 
					SHOW_HINTS="${SHOW_MORE_HINTS:-y}" repo_chk gitdir "${gitdir}" && 
					: ) && 
				(
					cd "${gitdir}" && 
					if test -z "${IS_BARE:-}" ;
						then local IS_BARE="$(repo_chk bare . echo)" ;
						else local IS_BARE="${IS_BARE:-}" ;
					fi && 
					eval "$(subs kwargs codes_bool IS_BARE '')" && 
					echo base_up: update from remote for "'${gitdir}'" && 
					while 
					! if ! "${__IS_BARE__}" ;
						then git ${GIT_FLAGS:-} pull ;
						else bare_play updator git ${GIT_FLAGS:-} remote update ;
					fi ;
					do 
						echo base_up: tried: "$((++try_pull_base_upgrade))" for '`'"$(if ! "${__IS_BARE__}" ;
							then echo "git ${GIT_FLAGS:-} pull" ;
							else echo "git ${GIT_FLAGS:-} remote update" ;
						fi)"'`' in "'${gitdir}'" && 
						:; 
					done && 
					echo base_up: updated in "'${gitdir}'" && 
					: ) && 
				:; 
			done && 
			: ) && 
		
		
		#: When a push having a too-big-size it may be refused by the remote, at that time you can try using this.
		#: But if one commit having a too-big-size, this util may not helps you, you may need to split this commit in a rebase.
		#: 
		#: Such as you have many 卷 in 杜光庭廣成集 folder, you might first: 
		#: 
		#: 
		#: :: 	find -- 杜光庭廣成集 -maxdepth 1 -type d | tac | while read -r -- p ;
		#: :: 	do 
		#: :: 		echo '$' "git add '$p' && git commit -m 'add files: $p'" && 
		#: :: 		git add "$p" && git -c gc.auto=0 commit -m "add files: '$p'" && 
		#: :: 		:;
		#: :: 	done
		#: 
		#: Then you can steping push them by: 
		#: 
		#: :: 	steping_push main cb
		#: :: 	steping_push main origin
		alias steping-push=steping_push && steping_push () 
		(
			local branch_name="${1}" && shift && 
			local remote_name="${1}" && shift && 
			
			git ${GIT_FLAGS:-} fetch "${remote_name}" "${branch_name}" && 
			git log --oneline --reverse "${remote_name}/${branch_name}".."${branch_name}" | while read -r -- hash msg
			do 
				echo : pushing "'$hash'" to "${remote_name}" :: "$msg" && 
				{ git ${GIT_FLAGS:-} push "${remote_name}" "$hash":"refs/heads/${branch_name}" || break ; } && 
				:; 
			done && 
			: ) && 
		
		alias c=cl cl=simple_cleaning && simple_cleaning () 
		(
			PRUNE_EXPIRE_TIME="${1:-${PRUNE_EXPIRE_TIME:-now}}" && 
			1>&2 echo cleaning: Working for "'$(_cmnd_tools _curr_ellipath)'". && 
			1>&2 echo cleaning: Executing '`'git prune --expire "$PRUNE_EXPIRE_TIME"'`' at "“$(date --iso-8601=seconds)”" ... && 
			git prune --expire now --dry-run && 
			git prune --expire now && 
			1>&2 echo cleaning: Executed '`'git prune --expire "$PRUNE_EXPIRE_TIME"'`' at "“$(date --iso-8601=seconds)”" done. && 
			: ) && 
		
		: :: && 
		
		eval "$(subs frames codes_tail)" && 
		
		: :: && 
		"$@" && 
		: ) && 
	
	
	flow_play__helper__ () 
	(
		echo && 
		echo 'Just for some working-flow demo. You can eval them as you like, or just copy them.' && 
		echo && 
		: ) && 
	alias flow=flow_play flow-play=flow_play && flow_play () 
	(
		eval "$(subs frames codes_head)" && 
		
		#. eval "$(_frame head_codes)" && 
		#. eval "$(_frame tail_codes)" && 
		_frame () 
		(
			head_codes () 
			(
				echo '
					case "${1}" in (@) : ;; (*) tool_codes '"'&&'"' ;; esac && 
					{ WORKING_TYPE="$1" && shift ; } && 
					: ' && 
				: ) && 
			
			tail_codes () 
			(
				echo '
					case "${WORKING_TYPE}" 
					in 
						(i|ini|init) codes_init  "$@" ;; 
						(d|dy|daily) codes_daily "$@" ;; 
						(@|extract) extract_codes "$@" ;; 
						(*) 1>&2 echo flow: Unknown working type: "'"'"'${WORKING_TYPE}'"'"'", only '"'"'`'"'"'init/daily'"'"'`'"'"' supported. ; return 16 ;;
					esac && 
					: ' && 
				: ) && 
			
			: :: && 
			"$@" && 
			: ) && 
		
		alias t=tools tools=tool_codes && tool_codes () 
		(
			echo '
				Mcd () { mkdir -p -- "$1" && cd "$1" && :; } && 
				Din () 
				{ 
					{ _dir="${1}" && shift ; } && 
					{ Mcd "$_dir" && 1>&2 echo : Dir now in: "'"'"'$(pwd)'"'"'" ... ; } && 
					"$@" && 
					:; 
				} && 
				din () ( Din "$@" ) && 
				
				_code_txz_params () 
				(
					echo '"'"'
						_source_name="${1}" && 
						_aim_name="${1}"-"${2:-00000000}" && 
						_txz_ext="${3:-tar.xz}" && 
						: '"'"' && 
					: ) && 
				untxz () 
				(
					_txz_file="${1}" && 
					xz --decompress --stdout -- "$_txz_file" | 
						tar -xf- && 
					: ) && 
				txz () 
				(
					eval "$(_code_txz_params)" && 
					tar -cf- -- "$_source_name" |
						xz -9 -- - > "$_aim_name"."$_txz_ext" && 
					: ) && 
				txzb3 ()
				(
					txz "$@" && 
					eval "$(_code_txz_params)" && 
					b3sum -- "$_aim_name"."$_txz_ext" | while read -r -- _hash _tmp ;
					do 
						mv "$_tmp" "$_aim_name - b3_$_hash"."$_txz_ext" && 
						:;
					break ; done && 
					#: b3sum
					#: - from: gh:BLAKE3-team/BLAKE3.git
					#: - dl: din 'b3sum.blake3.rs-srcs/cli' git-deck cp a --mirror -- https://github.com/BLAKE3-team/BLAKE3.git
					b3sum -- "$_source_name"-*."$_txz_ext" && 
					: ) && 
				: '"$*" && 
			: ) && 
		
		alias X=XXs XXs=XX_codes && XX_codes () 
		(
			: "That's a template of flow codes function."
			
			eval "$(_frame head_codes)" && #: head of frame .
			#: bodies of frame ..
			codes_init () ( : ... defines for: gd flow XXs init ... : ) && 
			codes_daily () ( : ... defines for: gd flow XXs daily ... : ) && 
			eval "$(_frame tail_codes)" && #: tail of frame .
			: ) && 
		
		
		alias u=utils utils=util_codes && util_codes () 
		(
			#: bp_clean <working-dir>
			bp_clean () 
			(
				{ WORKING_DIR="$1" && shift ; } && 
				echo '' && 
				if _cmnd_tools _assert_path "${WORKING_DIR}" ;
				then 
					find -- "${WORKING_DIR}" -type d -name '*.git' | while read -r -- _d ;
					do 
						echo din "'${_d}'" $'\t' 'git-deck sp c' '&&' '' && :; 
					done && 
					echo : "$*" && :; 
					:;
				else 
					echo echo : Path "\''${WORKING_DIR}'\'" not existed ... using emb mode ... '&&' '' && 
					echo find -- "'${WORKING_DIR}'" -type d -name "'*.git'" '|' 'while read -r -- _dir ;' && 
					echo do '' && 
					echo $'\t' din '"${_dir}"' $'\t' 'git-deck sp c && :;' '' && 
					echo done '&&' : "$*" && 
					:;
				fi && 
				: ) && 
			
			#: bp_upgrade <working-dir>
			bp_upgrade () 
			(
				{ WORKING_DIR="$1" && shift ; } && 
				{ _cmnd_tools _assert_path "${WORKING_DIR}" || return $? ; } && 
				
				echo '' && 
				find -- "${WORKING_DIR}" -type d -name '*.git' | while read -r -- _d ;
				do 
					echo '' && 
					echo din "'${_d}'" $'\t' 'git-deck bp up &&' '' && 
					echo din "'${_d}'" $'\t' 'git-deck sp c &&' '' && 
					:; 
				done && 
				echo '' && 
				echo : && 
				
				: ) && 
			
			#: bp_collupt <repo-dir> [<wts-entry> ...]
			bp_collupt () 
			(
				{ REPO_PATH="$1" && shift ; } && 
				{ _cmnd_tools _assert_path "${REPO_PATH}" || return $? ; } && 
				
				echo '' && 
				for wts_entry in "$@" ;
				do 
					echo '' && 
					echo din "'${_d}'" $'\t' git-deck cp coll upt "'step' '${wts_entry}'" '&&' '' && 
					echo din "'${_d}'" $'\t' git-deck sp c '&&' '' && 
					:; 
				done && 
				echo '' && 
				echo : && 
				
				: ) && 
			
			bp_extract () 
			(
				{ _workonig_dir="$1" && shift ; } && 
				{ _flow_name="$1" && shift ; } && 
				{ _cmnd_tools _assert_path "$_workonig_dir" || return $? ; } && 
				echo '' && 
				{ _dayz_ext="$(
					{ find -- "$_workonig_dir" -type d -name '*.git' | while read -r -- _d ;
					do 
						_url="$(cd "${_d}" && git remote get-url -- origin)" && 
						_dir="$(dirname "${_d}")" && 
						_day="$(cd "${_d}" && git show HEAD -s --format='%cd' --date 'format:%Y%m%d')" && 
						_wts="$(cd "${_d}/.." && find -- . -mindepth 2 -maxdepth 2 -type d -not -path "*/$(basename "${_d}")/*")" && 
						1>&7 echo gd flow "'${_flow_name}'" i h "'${_url}'" "${_dir}" "${_day}" $(echo "$_wts" | while IFS=/ read -r -- a b c ; do echo "${b}:${c}" ; done) && 
						echo "$_day" 1>&5 && 
						:; 
					done ; } 5>&1 | sort -r | head -n 1)" ; } 7>&1 && 
				echo gd flow "'${_flow_name}'" i e _ "${_workonig_dir}" "${_dayz_ext:-00000000}" && 
				echo '#..'$'\t' gd flow "'${_flow_name}'" d u "${_workonig_dir}" && 
				: ) && 
			
			: :: && 
			"$@" && 
			: )
		#. ASKING_MAXTRY=11 eval "$(gd flow m i a https://github.com/chad/iroh-drop.git iroh-drop.chad.iroh-src 20260801 tree:main tags:v0.1.3)"
		#. ASKING_MAXTRY=9 eval "$(gd flow m i h https://github.com/n0-computer/dumbpipe.git dumbpipe.iroh-pipe.n0computer-srcs/cli _ tree:main tags:v0.39.0)"
		#. ASKING_MAXTRY=9 eval "$(gd flow m i h https://github.com/n0-computer/dumbpipe.dev.git dumbpipe.iroh-pipe.n0computer-srcs/web _ tree:main)"
		#. eval "$(gd flow m i e _ dumbpipe.iroh-pipe.n0computer-srcs 20260720)"
		#. ASKING_MAXTRY=999 eval "$(gd flow m i a https://github.com/Hmbown/CodeWhale.git codewhale.coding-agent.whale-src 20260807 tree:main tags:v0.9.3)"
		#. ASKING_MAXTRY=1122 eval "$(gd flow m i a https://github.com/crynta/terax-ai.git terax.term.editor.ai-src 20260804 tree:main tags:v0.8.6)"
		#. ASKING_MAXTRY=33 eval "$(gd flow m i a https://github.com/safetensors/safetensors.git safetensors.store-distribute.tensors.huggingface-lib 20260616 tree:main tags:v0.8.0)"
		#. ASKING_MAXTRY=66 eval "$(gd flow m i h https://github.com/WebAssembly/WASI.git wasi.std.wit-srcs/wasi _ tree:main tags:v0.3.0)"
		#. ASKING_MAXTRY=66 eval "$(gd flow m i h https://github.com/wasix-org/wasix-witx.git wasi.std.wit-srcs/wasix _ tree:main)"
		#. eval "$(gd flow m i e _ wasi.std.wit-srcs 20260806)"
		#. ASKING_MAXTRY=99 eval "$(gd flow m i a https://github.com/Gaurav-Gosain/golars.git golars.cli-df.polars.go-src 20260425 tree:main tags:v0.1.8)"
		#. ASKING_MAXTRY=868 eval "$(gd flow m i a https://github.com/earendil-works/pi.git pi.agent-harness.tui-src 20260807 tree:main tags:v0.84.1)"
		#. ASKING_MAXTRY=777 eval "$(gd flow m i a https://github.com/sayanarijit/xplr.git xplr.file-expl.tui-src 20260806 tree:main tags:v1.1.0)"
		#. ASKING_MAXTRY=999 eval "$(gd flow m i a https://github.com/zerx-lab/FluxDown.git fluxdown.dm.zerxlab-src 20260806 tree:main tags:v0.3.2)"
		alias m=mirrors mirrors=mirror_codes && mirror_codes () 
		(
			eval "$(_frame head_codes)" && 
			
			#: gd flow mirrors init <all|home|ende> <repo-link> <path-into> <lastup-date> [<tree:|tags:> ...]
			#. gd flow mirrors init all https://github.com/chad/iroh-drop.git iroh-drop.chad.iroh-src 20260801 tree:main tags:v0.1.3
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/gleam.git       gleam.beam-typed.lang-srcs/'impl ⭐️' _ tree:main tags:v1.18.1)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/stdlib.git       gleam.beam-typed.lang-srcs/'std 🎁' _ tree:main tags:v1.0.5)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/playground.git  gleam.beam-typed.lang-srcs/'play 🥨' _ tree:main)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/erlang.git     gleam.beam-typed.lang-srcs/'erl-compatable 🐙' _ tree:main tags:v1.2.0)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/otp.git     gleam.beam-typed.lang-srcs/'otp-coresubtyping 📫' _ tree:main tags:v1.2.0)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/javascript.git  gleam.beam-typed.lang-srcs/'js-compatable 🌼' _ tree:main tags:v1.0.1)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/website.git                   gleam.beam-typed.lang-srcs/'.site 🏡' _  tree:main)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/cookbook.git                  gleam.beam-typed.lang-srcs/'.book 👩🏾‍🍳' _  tree:main)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/language-tour.git             gleam.beam-typed.lang-srcs/'.tour 👩🏽‍💻' _  tree:main)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/awesome-gleam.git             gleam.beam-typed.lang-srcs/'.awes 💯' _  tree:main)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/example-lisp-interpreter.git  gleam.beam-typed.lang-srcs/'.sexp 👾' _  tree:main)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/tree-sitter-gleam.git   gleam.beam-typed.lang-srcs/'parser-bind 🌳' _ tree:main tags:v1.1.0)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/crypto.git  gleam.beam-typed.lang-srcs/offilibs/'.hash ⛓️' _ tree:main tags:v1.6.0)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/regexp.git  gleam.beam-typed.lang-srcs/offilibs/'.regx 📇' _ tree:main tags:v1.1.1)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/deque.git   gleam.beam-typed.lang-srcs/offilibs/'.dque 🚃' _ tree:main tags:v1.0.0)"
			#. ASKING_MAXTRY=979 eval "$(gd flow m i h https://github.com/gleam-lang/time.git    gleam.beam-typed.lang-srcs/offilibs/'.dque 🕰️' _ tree:main tags:v1.8.0)"
			#. eval "$(gd flow m i e _ gleam.beam-typed.lang-srcs 20260806)"
			#. gd flow m i e _ gleam.beam-typed.lang-srcs 20260806
			#. ASKING_MAXTRY=999 eval "$(gd flow m i a https://github.com/zerx-lab/zap.git zap.terminal-sim.zerxlab-src 20260709 tree:main tags:v2026.07.09.1)"
			codes_init () 
			(
				{ WORKING_PART="$1" && shift ; } && 
				
				{ REPO_LINK="$1" && shift ; } && 
				{ PATH_INTO="$1" && shift ; } && 
				{ LASTUP_DATE="$1" && shift ; } && 
				
				codes_home () 
				(
					echo din "'${PATH_INTO}'" $'\t' "git-deck cp a --mirror -- ${REPO_LINK}" '&&' '' && 
					echo din "'${PATH_INTO}'/$(basename "${REPO_LINK}")" $'\t' "git-deck bp wts i $*" '&&' '' && 
					: ) && 
				codes_ende () 
				(
					codes_daily cl "${PATH_INTO}" '&&' '' && 
					echo din . $'\t' "txzb3 '${PATH_INTO}' ${LASTUP_DATE}"' && '"$*" && 
					: ) && 
				
				case "${WORKING_PART}" 
				in 
					(home|h) codes_home "$@" && echo : ;; 
					(ende|e) codes_ende : ;; 
					(a|all) codes_home "$@" && codes_ende : ;; 
					(*) 1>&2 echo mirrors: Unknown working part: "'${WORKING_PART}'", only '`'home/ende/all'`' supported. ; return 18 ;;
				esac && 
				: ) && 
			
			codes_daily () 
			(
				eval "$(subs frames codes_head)" && 
				
				#: gd flow mirrors daily cl <working-path>
				#. gd flow mirrors daily cl iroh.quic-traversal.n0computer-srcs
				alias c=cl && cl () ( util_codes bp_clean "$@" && : ) && 
				
				#: gd flow mirrors daily up <working-path>
				#. gd flow mirrors daily up iroh-drop.chad.iroh-src
				alias u=up && up () ( util_codes bp_upgrade "$@" && : ) && 
				
				eval "$(subs frames codes_tail)" && 
				
				: :: && 
				"$@" && 
				: ) && 
			
			#: flow m @ <workpath>
			#. gd flow m @ gopass.passwd-srcs
			#. eval "$(gd flow m d u gopass.passwd-srcs)"
			#. gd flow m @ gopass.passwd-srcs
			extract_codes () 
			(
				{ _workonig_dir="$1" && shift ; } && 
				util_codes bp_extract "${_workonig_dir}" m && 
				: ) && 
			
			eval "$(_frame tail_codes)" && 
			: ) && 
		
		
		alias c=collects colls=coll_codes coll_codes=collect_codes collects=collect_codes && collect_codes () 
		(
			eval "$(_frame head_codes)" && 
			
			#. flow c i a https://github.com/t8y2/dbx.git dbx.db-clients.wui-src 20260829 tree:main tree:gpui tags:v0.5.98
			#. ASKING_MAXTRY=888 eval "$(gd flow c i a https://github.com/t8y2/dbx.git dbx.db-clients.wui-src 20260829 tree:main tree:gpui tags:v0.5.98)"
			codes_init () 
			(
				{ WORKING_PART="$1" && shift ; } && 
				
				{ REPO_LINK="$1" && shift ; } && 
				{ PATH_INTO="$1" && shift ; } && 
				{ LASTUP_DATE="$1" && shift ; } && 
				
				codes_home () 
				(
					echo din "${PATH_INTO}" $'\t' "git-deck cp coll down ${REPO_LINK} --mirror < <(echo $*)" '&&' '' && 
					: ) && 
				
				codes_ende () 
				(
					codes_daily cl "${PATH_INTO}" '&&' '' && 
					echo din . $'\t' "txzb3 '${PATH_INTO}' ${LASTUP_DATE}-collect"' && '"$*" && 
					: ) && 
				
				case "${WORKING_PART}" 
				in 
					(home|h) codes_home "$@" && echo : ;; 
					(ende|e) codes_ende : ;; 
					(a|all) codes_home "$@" && codes_ende : ;; 
					(*) 1>&2 echo collects: Unknown working part: "'${WORKING_PART}'", only '`'home/ende/all'`' supported. ; return 18 ;;
				esac && 
				: ) && 
			
			codes_daily () 
			(
				eval "$(subs frames codes_head)" && 
				alias c=cl && cl () ( util_codes bp_clean "$@" && : ) && 
				alias u=up && up () ( util_codes bp_collupt "$@" && : ) && 
				eval "$(subs frames codes_tail)" && 
				: :: && 
				"$@" && 
				: ) && 
			
			#: flow c @ <workpath>
			#. gd flow c @ graphite.editor-svg.rs.wui-src
			extract_codes () 
			(
				{ _workonig_dir="$1" && shift ; } && 
				util_codes bp_extract "${_workonig_dir}" c && 
				: ) && 
			
			eval "$(_frame tail_codes)" && 
			: ) && 
		
		
		#. gd flow syncs init ./.syncing/pure.symbols/mabin.ls-src https://github.com/pure-symbols/mabynogion.spells.git gh:https://github.com/pure-symbols/mabynogion.spells.git cb:https://codeberg.org/pure-symbols/mabynogion.spells.git dr:https://git.disroot.org/pure.symbols/mabynogion.spells.git
		#. gd flow syncs init ./.syncing/pure.symbols/pure.fun-src https://github.com/pure-symbols/pure.lexicals.git gh:https://github.com/pure-symbols/pure.lexicals.git cb:https://codeberg.org/pure-symbols/pure.lexicals.git dr:https://git.disroot.org/pure.symbols/pure.lexicals.git
		#. gd flow syncs init ./.syncing/amberyhm/lang.note-src https://github.com/yhm-amber/lang-note.git gh:https://github.com/yhm-amber/lang-note.git cb:https://codeberg.org/yhm-amber/lang-note.git dr:https://git.disroot.org/yhm-amber/lang-note.git
		#. gd flow syncs daily ./.syncing/pure.symbols/mabin.ls-src
		#. gd flow syncs daily ./.syncing/pure.symbols mabin.ls-src
		#. gd flow syncs daily ./.syncing/pure.symbols *
		#. ASKING_MAXTRY=8 eval "$(gd flow syncs init ./mabin.ls-src https://github.com/pure-symbols/mabynogion.spells.git gh:https://github.com/pure-symbols/mabynogion.spells.git cb:https://codeberg.org/pure-symbols/mabynogion.spells.git dr:https://git.disroot.org/pure.symbols/mabynogion.spells.git)"
		#. ASKING_MAXTRY=8 eval "$(gd flow syncs daily . *)"
		alias s=syncs syncs=sync_codes && sync_codes () 
		(
			eval "$(_frame head_codes)" && 
			{ WORKING_DIR="$1" && shift ; } && 
			
			codes_init () 
			(
				{ CLONE_LINK="$1" && shift ; } && 
				echo : clone repo '&& ' && 
				echo din "${WORKING_DIR}" $'\t' "git-deck cp a --bare -- ${CLONE_LINK}" '&&' '' && 
				echo : add remotes '&& ' && 
				echo din "${WORKING_DIR}" $'\t' "git-deck sp rmts a $(basename "${CLONE_LINK}")"' \' && 
				for rmt_pair in "$@" ;
				do echo $'\t' "$rmt_pair" '\' && :; done && 
				echo $'\t' '&&' : && 
				: ) && 
			codes_daily () 
			(
				: echo din "${WORKING_DIR}" $'\t' 'git-deck sp all-sync' "${*:-.}" && 
				for d in "${@:-.}" ;
				do echo din "${WORKING_DIR}" $'\t' 'git-deck sp all-sync' "'$d'" '&&' && :; done && 
				echo : && 
				: ) && 
			
			eval "$(_frame tail_codes)" && 
			: ) && 
		
		: :: && 
		
		eval "$(subs frames codes_tail)" && 
		
		: :: && 
		"$@" && 
		: ) && 
	
	
	: :: && 
	
	eval "$(subs frames codes_tail)" && 
	
	: :: && 
	
	"$@" && 
	: ) && 

eval "$(SUB_HINTS='git-deck alias(es) here:' EVAL_PLACE=out MARK_MORE=GIT_DECKS PKG_SUBS='libs subs lang' libs subs frames codes_tail)" && 

# : \
git_decks "$@" && :




###	alias to fn must having `function` mark,
###	 or if already having `alias foo-a='foo_a'`,
###	 then the define like `foo-a () ( foo_a )` could
###	 immediately become `foo_a () ( foo_a )`,
###	 and that must making problem(s);
###	and if define like `function foo-a () ( foo_a )`, the `foo-a` in it
###	 won't be replaced implicitly, because the
###	 implicitly-replacement of the alias only effected on
###	 the first word in code.
###	see: https://stackoverflow.com/questions/79966887/how-could-this-dash-style-named-function-makes-infinity-calling-in-bash

## pull/push --all
#  - in push: Push all branches
#  - in pull: Fetch all remotes

# git symbolic-ref HEAD #: 查 HEAD 指向、用 cat ./HEAD 也能看到相应信息
# git symbolic-ref HEAD refs/heads/some-other-branch #: 变 HEAD 指向
# git config --global -- alias.decks '!/usr/bin/env bash ~/.local/git-deck.sh'

