-include .env

deploy-sepolia:
	@forge script script/deploy_fundMe.s.sol:deploy_fundMe \
		--rpc-url $(SEPOLIA_RPC_URL) \
		--private-key $(METAMASK_PRIVATE_KEY) \
		--broadcast \
		--verify \
		--etherscan-api-key $(ETHERSCAN_API_KEY) \
		-vvvv


fund-sepolia:
	@cast send $(CONTRACT_ADDRESS) "fund()" \
	--value 10000000000000000 \
	--rpc-url $(SEPOLIA_RPC_URL) \
	--private-key $(METAMASK_PRIVATE_KEY)

withdraw-sepolia:
	@cast send $(CONTRACT_ADDRESS) "withdraw()" \
	--rpc-url $(SEPOLIA_RPC_URL) \
	--private-key $(METAMASK_PRIVATE_KEY)