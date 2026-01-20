using StructuredNotes.Service.Services;
using StructuredNotes.Service.Workers;

var builder = Host.CreateApplicationBuilder(args);

// Add Nethereum Service
builder.Services.AddSingleton<NethereumService>();

// Add Hosted Service (Worker)
builder.Services.AddHostedService<OracleWorker>();

var host = builder.Build();
host.Run();
