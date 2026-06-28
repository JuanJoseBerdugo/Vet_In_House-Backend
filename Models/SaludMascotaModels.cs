using System.ComponentModel.DataAnnotations;

namespace VetInHouse.Models;

public record CrearVacunaMascotaRequest(
    [Required] string Nombre,
    [Required] DateTime FechaAplicacion,
    DateTime? FechaProxima,
    string? Veterinario,
    string? Lote,
    string? Notas,
    string? DocumentoUrl
);

public record VacunaMascotaResponse(
    Guid Id,
    Guid MascotaId,
    string Nombre,
    DateTime FechaAplicacion,
    DateTime? FechaProxima,
    string? Veterinario,
    string? Lote,
    string? Notas,
    string? DocumentoUrl
);

public record CrearHistorialMedicoMascotaRequest(
    string Tipo,
    [Required] string Titulo,
    [Required] string Descripcion,
    DateTime? Fecha,
    string? Profesional,
    string? DocumentoUrl
);

public record HistorialMedicoMascotaResponse(
    Guid Id,
    Guid MascotaId,
    string Tipo,
    string Titulo,
    string Descripcion,
    DateTime Fecha,
    string? Profesional,
    string? DocumentoUrl
);
