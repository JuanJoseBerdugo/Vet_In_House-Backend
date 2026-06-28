using Supabase;

namespace VetInHouse.Services;

public class SupabaseService
{
    public string Url { get; }
    public string ServiceRoleKey { get; }
    public Client AnonClient { get; }
    public Client AdminClient { get; }

    public SupabaseService(IConfiguration config)
    {
        Url = config["Supabase:Url"] ?? throw new InvalidOperationException("Supabase:Url no configurado");
        var anonKey = config["Supabase:AnonKey"] ?? throw new InvalidOperationException("Supabase:AnonKey no configurado");
        ServiceRoleKey = config["Supabase:ServiceRoleKey"] ?? throw new InvalidOperationException("Supabase:ServiceRoleKey no configurado");

        AnonClient = new Client(Url, anonKey, new SupabaseOptions
        {
            AutoRefreshToken = false,
            AutoConnectRealtime = false
        });

        AdminClient = new Client(Url, ServiceRoleKey, new SupabaseOptions
        {
            AutoRefreshToken = false,
            AutoConnectRealtime = false
        });
    }

    public async Task InitAsync()
    {
        await AnonClient.InitializeAsync();
        await AdminClient.InitializeAsync();
    }
}
