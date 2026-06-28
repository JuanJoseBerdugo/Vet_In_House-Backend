using Microsoft.AspNetCore.Mvc;
using VetInHouse.Models;
using VetInHouse.Services;

namespace VetInHouse.Controllers;

[ApiController]
[Route("api/marketing")]
public class MarketingController(MarketingService marketingService) : ControllerBase
{
    [HttpGet("promociones")]
    public async Task<IActionResult> GetPromociones()
    {
        var promociones = await marketingService.GetPromocionesAsync();
        return Ok(ApiResponse<List<PromocionPetshopResponse>>.Ok(promociones));
    }

    [HttpGet("aliados")]
    public async Task<IActionResult> GetAliados([FromQuery] string? tipoServicio)
    {
        var aliados = await marketingService.GetAliadosAsync(tipoServicio);
        return Ok(ApiResponse<List<AliadoServicioResponse>>.Ok(aliados));
    }

    [HttpGet("extras")]
    public async Task<IActionResult> GetExtras([FromQuery] string? tipoServicio)
    {
        var extras = await marketingService.GetExtrasAsync(tipoServicio);
        return Ok(ApiResponse<List<ServicioExtraResponse>>.Ok(extras));
    }

    [HttpGet("premium/planes")]
    public async Task<IActionResult> GetPlanesPremium()
    {
        var planes = await marketingService.GetPlanesPremiumAsync();
        return Ok(ApiResponse<List<PlanPremiumResponse>>.Ok(planes));
    }

    [HttpGet("aliados/{aliadoId:guid}/resenas")]
    public async Task<IActionResult> GetResenas(Guid aliadoId)
    {
        var resenas = await marketingService.GetResenasAsync(aliadoId);
        return Ok(ApiResponse<List<ResenaServicioResponse>>.Ok(resenas));
    }

    [HttpGet("aliados/{aliadoId:guid}/disponibilidad")]
    public async Task<IActionResult> GetDisponibilidad(Guid aliadoId)
    {
        var disponibilidad = await marketingService.GetDisponibilidadAsync(aliadoId);
        return Ok(ApiResponse<List<DisponibilidadAliadoResponse>>.Ok(disponibilidad));
    }
}
