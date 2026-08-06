if command -v iptables > /dev/null 2>&1; then
	alias ipt-ls='sudo iptables -L -n --line-num -v'
fi
