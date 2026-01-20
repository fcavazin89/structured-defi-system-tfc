using StructuredNotes.Service.Services;

namespace StructuredNotes.Service.Workers
{
    public class OracleWorker : BackgroundService
    {
        private readonly ILogger<OracleWorker> _logger;
        private readonly NethereumService _nethereumService;

        public OracleWorker(ILogger<OracleWorker> logger, NethereumService nethereumService)
        {
            _logger = logger;
            _nethereumService = nethereumService;
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            _logger.LogInformation("Oracle Worker Interface started running at: {time}", DateTimeOffset.Now);

            while (!stoppingToken.IsCancellationRequested)
            {
                try
                {
                    // 1. Fetch External Data (Mocked IPCA/SELIC/B3)
                    decimal simulatedIpca = GenerateSimulatedPrice(5.5m); // 5.5% IPCA mock
                    
                    _logger.LogInformation($"Fetched external data: IPCA = {simulatedIpca}%");

                    // 2. Submit to Blockchain via Nethereum
                    await _nethereumService.SubmitPriceAsync("IPCA", simulatedIpca, stoppingToken);
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "Error in Oracle Worker loop");
                }

                // Wait 30 seconds before next update
                await Task.Delay(30000, stoppingToken);
            }
        }

        private decimal GenerateSimulatedPrice(decimal basePrice)
        {
            var rand = new Random();
            return basePrice + (decimal)(rand.NextDouble() * 0.5 - 0.25);
        }
    }
}
