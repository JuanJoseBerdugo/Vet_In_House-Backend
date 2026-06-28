using Postgrest.Attributes;
using Postgrest.Models;

namespace VetInHouse.Entities;

[Table("vacunas_mascotas")]
public class VacunaMascotaEntity : BaseModel
{
    [PrimaryKey("id", false)]
    public Guid Id { get; set; }

    [Column("mascota_id")]
    public Guid MascotaId { get; set; }

    [Column("nombre")]
    public string Nombre { get; set; } = string.Empty;

    [Column("fecha_aplicacion")]
    public DateTime FechaAplicacion { get; set; }

    [Column("fecha_proxima")]
    public DateTime? FechaProxima { get; set; }

    [Column("veterinario")]
    public string? Veterinario { get; set; }

    [Column("lote")]
    public string? Lote { get; set; }

    [Column("notas")]
    public string? Notas { get; set; }

    [Column("documento_url")]
    public string? DocumentoUrl { get; set; }

    [Column("created_at")]
    public DateTime CreatedAt { get; set; }
}

[Table("historial_medico_mascotas")]
public class HistorialMedicoMascotaEntity : BaseModel
{
    [PrimaryKey("id", false)]
    public Guid Id { get; set; }

    [Column("mascota_id")]
    public Guid MascotaId { get; set; }

    [Column("tipo")]
    public string Tipo { get; set; } = "consulta";

    [Column("titulo")]
    public string Titulo { get; set; } = string.Empty;

    [Column("descripcion")]
    public string Descripcion { get; set; } = string.Empty;

    [Column("fecha")]
    public DateTime Fecha { get; set; } = DateTime.UtcNow;

    [Column("profesional")]
    public string? Profesional { get; set; }

    [Column("documento_url")]
    public string? DocumentoUrl { get; set; }

    [Column("created_at")]
    public DateTime CreatedAt { get; set; }
}
