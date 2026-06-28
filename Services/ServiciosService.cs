using Postgrest;
using VetInHouse.Entities;
using VetInHouse.Models;

namespace VetInHouse.Services;

public class ServiciosService(SupabaseService supabase)
{
    private static readonly string[] EstadosValidos = ["en_progreso", "finalizado", "cancelado"];
    private static readonly string[] TiposServicioValidos = ["paseo", "veterinaria", "peluqueria"];

    public async Task<ServicioResponse> SolicitarAsync(Guid clienteId, SolicitarServicioRequest request)
    {
        var tipoServicio = NormalizarTipoServicio(request.TipoServicio);

        // Obtener tarifa activa
        var tarifaResult = await supabase.AdminClient
            .From<TarifaEntity>()
            .Filter("tipo_servicio", Constants.Operator.Equals, tipoServicio)
            .Filter("activa", Constants.Operator.Equals, "true")
            .Get();

        var tarifa = tarifaResult.Models.FirstOrDefault();
        var tarifaPorHora = tarifa?.PrecioPorHora ?? TarifaBasePorTipo(tipoServicio);
        var tarifaTotal = (tarifa?.PrecioBase ?? 0) + (tarifaPorHora * request.Horas);

        var servicio = new ServicioEntity
        {
            ClienteId = clienteId,
            MascotaId = request.MascotaId,
            TipoServicio = tipoServicio,
            Horas = request.Horas,
            TarifaPorHora = tarifaPorHora,
            TarifaTotal = tarifaTotal,
            Estado = "buscando",
            UbicacionLat = request.UbicacionLat,
            UbicacionLng = request.UbicacionLng,
            Direccion = request.Direccion,
            Notas = request.Notas,
            UpdatedAt = DateTime.UtcNow
        };

        var inserted = await supabase.AdminClient.From<ServicioEntity>().Insert(servicio);
        return ToResponse(inserted.Models.First());
    }

    public async Task<List<ServicioResponse>> GetDisponiblesAsync()
    {
        var result = await supabase.AdminClient
            .From<ServicioEntity>()
            .Filter("estado", Constants.Operator.Equals, "buscando")
            .Get();

        return result.Models.Select(ToResponse).ToList();
    }

    public async Task<ServicioResponse?> AceptarAsync(Guid servicioId, Guid paseadorId)
    {
        var existing = await GetByIdAsync(servicioId);
        if (existing is null || existing.Estado != "buscando") return null;

        var updated = new ServicioEntity
        {
            Id = servicioId,
            ClienteId = existing.ClienteId,
            MascotaId = existing.MascotaId,
            PaseadorId = paseadorId,
            TipoServicio = existing.TipoServicio,
            Horas = existing.Horas,
            TarifaPorHora = existing.TarifaPorHora,
            TarifaTotal = existing.TarifaTotal,
            Estado = "aceptado",
            UbicacionLat = existing.UbicacionLat,
            UbicacionLng = existing.UbicacionLng,
            Direccion = existing.Direccion,
            Notas = existing.Notas,
            UpdatedAt = DateTime.UtcNow
        };

        var result = await supabase.AdminClient.From<ServicioEntity>().Update(updated);
        return ToResponse(result.Models.First());
    }

    public async Task<ServicioResponse?> CambiarEstadoAsync(Guid servicioId, Guid userId, CambiarEstadoRequest request)
    {
        if (!EstadosValidos.Contains(request.Estado)) return null;

        var existing = await GetByIdAsync(servicioId);
        if (existing is null) return null;

        // Verificar que el solicitante sea parte del servicio
        if (existing.ClienteId != userId && existing.PaseadorId != userId) return null;

        var updated = new ServicioEntity
        {
            Id = servicioId,
            ClienteId = existing.ClienteId,
            MascotaId = existing.MascotaId,
            PaseadorId = existing.PaseadorId,
            TipoServicio = existing.TipoServicio,
            Horas = existing.Horas,
            TarifaPorHora = existing.TarifaPorHora,
            TarifaTotal = existing.TarifaTotal,
            Estado = request.Estado,
            UbicacionLat = existing.UbicacionLat,
            UbicacionLng = existing.UbicacionLng,
            Direccion = existing.Direccion,
            Notas = existing.Notas,
            UpdatedAt = DateTime.UtcNow
        };

        var result = await supabase.AdminClient.From<ServicioEntity>().Update(updated);
        return ToResponse(result.Models.First());
    }

    public async Task<List<ServicioResponse>> GetHistorialAsync(Guid userId)
    {
        // Todos los servicios del cliente (cualquier estado)
        var clienteResult = await supabase.AdminClient
            .From<ServicioEntity>()
            .Filter("cliente_id", Constants.Operator.Equals, userId.ToString())
            .Get();

        // Todos los servicios donde el usuario sea paseador
        var paseadorResult = await supabase.AdminClient
            .From<ServicioEntity>()
            .Filter("paseador_id", Constants.Operator.Equals, userId.ToString())
            .Get();

        return clienteResult.Models
            .Concat(paseadorResult.Models)
            .DistinctBy(x => x.Id)
            .OrderByDescending(x => x.CreatedAt)
            .Select(ToResponse)
            .ToList();
    }

    private async Task<ServicioEntity?> GetByIdAsync(Guid id)
    {
        var result = await supabase.AdminClient
            .From<ServicioEntity>()
            .Filter("id", Constants.Operator.Equals, id.ToString())
            .Get();
        return result.Models.FirstOrDefault();
    }

    public async Task<ServicioEntity?> GetServicioParaUsuarioAsync(Guid servicioId, Guid userId)
    {
        var servicio = await GetByIdAsync(servicioId);
        if (servicio is null) return null;

        return servicio.ClienteId == userId || servicio.PaseadorId == userId
            ? servicio
            : null;
    }

    private static string NormalizarTipoServicio(string? tipoServicio)
    {
        var tipo = string.IsNullOrWhiteSpace(tipoServicio)
            ? "paseo"
            : tipoServicio.Trim().ToLowerInvariant();

        if (!TiposServicioValidos.Contains(tipo))
            throw new InvalidOperationException("Tipo de servicio invalido. Usa paseo, veterinaria o peluqueria.");

        return tipo;
    }

    private static decimal TarifaBasePorTipo(string tipoServicio) => tipoServicio switch
    {
        "veterinaria" => 70000m,
        "peluqueria" => 55000m,
        _ => 25000m
    };

    private static ServicioResponse ToResponse(ServicioEntity s) =>
        new(s.Id, s.ClienteId, s.PaseadorId, s.MascotaId,
            s.TipoServicio,
            s.Horas, s.TarifaPorHora, s.TarifaTotal,
            s.Estado, s.UbicacionLat, s.UbicacionLng,
            s.Direccion, s.Notas, s.CreatedAt);
}
