using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using VetInHouse.Models;
using VetInHouse.Services;

namespace VetInHouse.Controllers;

[ApiController]
[Route("api/mascotas/{mascotaId:guid}")]
[Authorize]
public class SaludMascotasController(SaludMascotasService saludMascotasService) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirst("sub")?.Value
        ?? throw new UnauthorizedAccessException());

    [HttpGet("vacunas")]
    public async Task<IActionResult> GetVacunas(Guid mascotaId)
    {
        var vacunas = await saludMascotasService.GetVacunasAsync(mascotaId, UserId);
        if (vacunas is null) return NotFound(ApiResponse.Fail("Mascota no encontrada"));

        return Ok(ApiResponse<List<VacunaMascotaResponse>>.Ok(vacunas));
    }

    [HttpPost("vacunas")]
    public async Task<IActionResult> CrearVacuna(Guid mascotaId, [FromBody] CrearVacunaMascotaRequest request)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);

        var vacuna = await saludMascotasService.CrearVacunaAsync(mascotaId, UserId, request);
        if (vacuna is null) return NotFound(ApiResponse.Fail("Mascota no encontrada"));

        return CreatedAtAction(nameof(GetVacunas), new { mascotaId }, ApiResponse<VacunaMascotaResponse>.Ok(vacuna));
    }

    [HttpGet("historial-medico")]
    public async Task<IActionResult> GetHistorialMedico(Guid mascotaId)
    {
        var historial = await saludMascotasService.GetHistorialAsync(mascotaId, UserId);
        if (historial is null) return NotFound(ApiResponse.Fail("Mascota no encontrada"));

        return Ok(ApiResponse<List<HistorialMedicoMascotaResponse>>.Ok(historial));
    }

    [HttpPost("historial-medico")]
    public async Task<IActionResult> CrearHistorialMedico(
        Guid mascotaId,
        [FromBody] CrearHistorialMedicoMascotaRequest request)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);

        var record = await saludMascotasService.CrearHistorialAsync(mascotaId, UserId, request);
        if (record is null) return NotFound(ApiResponse.Fail("Mascota no encontrada"));

        return CreatedAtAction(
            nameof(GetHistorialMedico),
            new { mascotaId },
            ApiResponse<HistorialMedicoMascotaResponse>.Ok(record));
    }
}
