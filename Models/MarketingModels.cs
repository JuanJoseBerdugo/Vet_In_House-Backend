namespace VetInHouse.Models;

public record AliadoServicioResponse(
    Guid Id,
    string TipoServicio,
    string Nombre,
    string? FotoUrl,
    string Bio,
    decimal Rating,
    int Reviews,
    decimal DistanciaKm,
    int EtaMin,
    int Hue,
    string? Badge,
    List<string> Especialidades,
    decimal PrecioBase,
    int ExperienciaAnios
);

public record ServicioExtraResponse(
    Guid Id,
    string TipoServicio,
    string Nombre,
    string Descripcion,
    decimal Precio,
    int Orden
);

public record PlanPremiumResponse(
    Guid Id,
    string Nombre,
    string Descripcion,
    decimal PrecioMensual,
    string? Etiqueta,
    List<string> Beneficios,
    int Orden
);

public record PromocionPetshopResponse(
    Guid Id,
    string Titulo,
    string Descripcion,
    string? ImagenUrl,
    string CtaLabel,
    string Tipo,
    int? DescuentoPorcentaje,
    Guid? ProductoId,
    DateTime? FechaInicio,
    DateTime? FechaFin,
    int Orden
);

public record ResenaServicioResponse(
    Guid Id,
    Guid AliadoId,
    string ClienteNombre,
    decimal Rating,
    string Comentario,
    DateTime CreatedAt
);

public record DisponibilidadAliadoResponse(
    Guid Id,
    Guid AliadoId,
    int DiaSemana,
    string HoraInicio,
    string HoraFin
);
