using Microsoft.AspNetCore.Mvc;
using VetInHouse.Models;

namespace VetInHouse.Controllers;

[ApiController]
[Route("api/health")]
public class HealthController : ControllerBase
{
    [HttpGet]
    public IActionResult Get()
    {
        return Ok(ApiResponse<object>.Ok(new
        {
            status = "ok",
            service = "Vet In House API",
            timestamp = DateTime.UtcNow
        }));
    }
}
