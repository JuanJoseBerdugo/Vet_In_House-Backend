using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using VetInHouse.Models;
using VetInHouse.Services;

namespace VetInHouse.Controllers;

[ApiController]
[Route("api/tracking")]
[Authorize]
public class TrackingController(TrackingService trackingService) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirst("sub")?.Value
        ?? throw new UnauthorizedAccessException());

    [HttpPost("{servicioId:guid}")]
    public async Task<IActionResult> RegistrarPosicion(Guid servicioId, [FromBody] TrackingRequest request)
    {
        var result = await trackingService.RegistrarPosicionAsync(servicioId, UserId, request);
        if (result is null) return Forbid();

        return Ok(ApiResponse<TrackingResponse>.Ok(result));
    }

    [HttpGet("{servicioId:guid}")]
    public async Task<IActionResult> GetUltimaPosicion(Guid servicioId)
    {
        var result = await trackingService.GetUltimaPosicionAsync(servicioId, UserId);
        if (result is null) return NotFound(ApiResponse.Fail("Sin datos de tracking para este servicio"));

        return Ok(ApiResponse<TrackingResponse>.Ok(result));
    }
}
