using Nethereum.Web3;
using Nethereum.Contracts;
using Nethereum.RPC.Eth.DTOs;
using Nethereum.Hex.HexTypes;
using System.Numerics;

namespace StructuredNotes.Service.Services
{
    public class NethereumService
    {
        private readonly Web3 _web3;
        private readonly ILogger<NethereumService> _logger;
        private readonly string _oracleAddress;
        private readonly string _privateKey;
        private readonly string _rpcUrl;

        // Contract ABI for submitPriceWithProof
        // function submitPriceWithProof(bytes32 assetId, uint256 timestamp, uint256 price, uint256[2] a, uint256[2][2] b, uint256[2] c, uint256[4] input)
        private const string ZK_ORACLE_ABI = @"[{""inputs"":[{""internalType"":""bytes32"",""name"":""assetId"",""type"":""bytes32""},{""internalType"":""uint256"",""name"":""timestamp"",""type"":""uint256""},{""internalType"":""uint256"",""name"":""price"",""type"":""uint256""},{""internalType"":""uint256[2]"",""name"":""a"",""type"":""uint256[2]""},{""internalType"":""uint256[2][2]"",""name"":""b"",""type"":""uint256[2][2]""},{""internalType"":""uint256[2]"",""name"":""c"",""type"":""uint256[2]""},{""internalType"":""uint256[4]"",""name"":""input"",""type"":""uint256[4]""}],""name"":""submitPriceWithProof"",""outputs"":[],""stateMutability"":""nonpayable"",""type"":""function""}]";

        public NethereumService(IConfiguration config, ILogger<NethereumService> logger)
        {
            _logger = logger;
            _rpcUrl = config["Blockchain:RpcUrl"] ?? "http://127.0.0.1:8545";
            _privateKey = config["Blockchain:PrivateKey"] ?? throw new ArgumentNullException("Blockchain:PrivateKey");
            _oracleAddress = config["Blockchain:OracleAddress"] ?? throw new ArgumentNullException("Blockchain:OracleAddress");

            var account = new Nethereum.Web3.Accounts.Account(_privateKey);
            _web3 = new Web3(account, _rpcUrl);
        }

        public async Task SubmitPriceAsync(string assetSymbol, decimal price, CancellationToken processingToken)
        {
            try
            {
                _logger.LogInformation($"Preparing ZK proof transaction for {assetSymbol} at {price}");

                var contract = _web3.Eth.GetContract(ZK_ORACLE_ABI, _oracleAddress);
                var submitFunction = contract.GetFunction("submitPriceWithProof");

                // MOCK ZK Proof Generation (In production, this would come from a prover service)
                var a = new BigInteger[] { 1, 2 };
                var b = new BigInteger[][] { new BigInteger[] { 1, 2 }, new BigInteger[] { 3, 4 } };
                var c = new BigInteger[] { 1, 2 };
                var input = new BigInteger[] { 1, 2, 3, 4 };

                var assetIdBytes = System.Text.Encoding.UTF8.GetBytes(assetSymbol);
                var assetIdHash = new Nethereum.Util.Sha3Keccack().CalculateHash(assetIdBytes);
                var assetId = assetIdHash.HexToByteArray();
                
                var timestamp = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
                var priceWei = Web3.Convert.ToWei(price); // Simplified scaling

                var gasEstimate = await submitFunction.EstimateGasAsync(assetId, timestamp, priceWei, a, b, c, input);
                var receipt = await submitFunction.SendTransactionAndWaitForReceiptAsync(
                    _web3.TransactionManager.Account.Address, 
                    gasEstimate, 
                    new HexBigInteger(0), 
                    null, 
                    assetId, timestamp, priceWei, a, b, c, input
                );

                if (receipt.Status.Value == 1)
                {
                    _logger.LogInformation($"Price submitted successfully! TxHash: {receipt.TransactionHash}");
                }
                else
                {
                    _logger.LogError($"Transaction failed! TxHash: {receipt.TransactionHash}");
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error submitting price to smart contract");
                throw;
            }
        }
    }
}
