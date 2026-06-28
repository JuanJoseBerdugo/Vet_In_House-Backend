using Postgrest.Attributes;
using Postgrest.Models;

namespace VetInHouse.Entities;

[Table("aliados_servicio")]
public class AliadoServicioEntity : BaseModel
{
    [PrimaryKey("id", false)]
    public Guid Id { get; set; }

    [Column("tipo_servicio")]
    public string TipoServicio { get; set; } = string.Empty;

    [Column("nombre")]
    public string Nombre { get; set; } = string.Empty;

    [Column("foto_url")]
    public string? FotoUrl { get; set; }

    [Column("bio")]
    public string Bio { get; set; } = string.Empty;

    [Column("rating")]
    public decimal Rating { get; set; }

    [Column("reviews")]
    public int Reviews { get; set; }

    [Column("distancia_km")]
    public decimal DistanciaKm { get; set; }

    [Column("eta_min")]
    public int EtaMin { get; set; }

    [Column("hue")]
    public int Hue { get; set; }

    [Column("badge")]
    public string? Badge { get; set; }

    [Column("especialidades")]
    public string Especialidades { get; set; } = string.Empty;

    [Column("precio_base")]
    public decimal PrecioBase { get; set; }

    [Column("experiencia_anios")]
    public int ExperienciaAnios { get; set; }

    [Column("activo")]
    public bool Activo { get; set; } = true;
}

[Table("servicio_extras")]
public class ServicioExtraEntity : BaseModel
{
    [PrimaryKey("id", false)]
    public Guid Id { get; set; }

    [Column("tipo_servicio")]
    public string TipoServicio { get; set; } = string.Empty;

    [Column("nombre")]
    public string Nombre { get; set; } = string.Empty;

    [Column("descripcion")]
    public string Descripcion { get; set; } = string.Empty;

    [Column("precio")]
    public decimal Precio { get; set; }

    [Column("orden")]
    public int Orden { get; set; }

    [Column("activo")]
    public bool Activo { get; set; } = true;
}

[Table("planes_premium")]
public class PlanPremiumEntity : BaseModel
{
    [PrimaryKey("id", false)]
    public Guid Id { get; set; }

    [Column("nombre")]
    public string Nombre { get; set; } = string.Empty;

    [Column("descripcion")]
    public string Descripcion { get; set; } = string.Empty;

    [Column("precio_mensual")]
    public decimal PrecioMensual { get; set; }

    [Column("etiqueta")]
    public string? Etiqueta { get; set; }

    [Column("beneficios")]
    public string Beneficios { get; set; } = string.Empty;

    [Column("orden")]
    public int Orden { get; set; }

    [Column("activo")]
    public bool Activo { get; set; } = true;
}

[Table("promociones_petshop")]
public class PromocionPetshopEntity : BaseModel
{
    [PrimaryKey("id", false)]
    public Guid Id { get; set; }

    [Column("titulo")]
    public string Titulo { get; set; } = string.Empty;

    [Column("descripcion")]
    public string Descripcion { get; set; } = string.Empty;

    [Column("imagen_url")]
    public string? ImagenUrl { get; set; }

    [Column("cta_label")]
    public string CtaLabel { get; set; } = string.Empty;

    [Column("tipo")]
    public string Tipo { get; set; } = string.Empty;

    [Column("descuento_porcentaje")]
    public int? DescuentoPorcentaje { get; set; }

    [Column("producto_id")]
    public Guid? ProductoId { get; set; }

    [Column("fecha_inicio")]
    public DateTime? FechaInicio { get; set; }

    [Column("fecha_fin")]
    public DateTime? FechaFin { get; set; }

    [Column("orden")]
    public int Orden { get; set; }

    [Column("activo")]
    public bool Activo { get; set; } = true;
}

[Table("resenas_servicios")]
public class ResenaServicioEntity : BaseModel
{
    [PrimaryKey("id", false)]
    public Guid Id { get; set; }

    [Column("aliado_id")]
    public Guid AliadoId { get; set; }

    [Column("cliente_nombre")]
    public string ClienteNombre { get; set; } = string.Empty;

    [Column("rating")]
    public decimal Rating { get; set; }

    [Column("comentario")]
    public string Comentario { get; set; } = string.Empty;

    [Column("activo")]
    public bool Activo { get; set; } = true;

    [Column("created_at")]
    public DateTime CreatedAt { get; set; }
}

[Table("disponibilidad_aliados")]
public class DisponibilidadAliadoEntity : BaseModel
{
    [PrimaryKey("id", false)]
    public Guid Id { get; set; }

    [Column("aliado_id")]
    public Guid AliadoId { get; set; }

    [Column("dia_semana")]
    public int DiaSemana { get; set; }

    [Column("hora_inicio")]
    public string HoraInicio { get; set; } = string.Empty;

    [Column("hora_fin")]
    public string HoraFin { get; set; } = string.Empty;

    [Column("activo")]
    public bool Activo { get; set; } = true;
}
