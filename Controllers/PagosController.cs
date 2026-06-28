using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Postgrest;
using VetInHouse.Entities;
using VetInHouse.Models;
using VetInHouse.Services;

namespace VetInHouse.Controllers;

[ApiController]
[Route("api/pagos")]
[Authorize]
public class PagosController(
    SupabaseService supabase,
    ServiciosService serviciosService,
    ShopService shopService) : ControllerBase
{
    private Guid UserId => Guid.Parse(User.FindFirst("sub")?.Value
        ?? throw new UnauthorizedAccessException());

    [HttpGet("mios")]
    public async Task<IActionResult> GetMisPagos()
    {
        var result = await supabase.AdminClient
            .From<PagoEntity>()
            .Filter("cliente_id", Constants.Operator.Equals, UserId.ToString())
            .Get();

        var pagos = result.Models
            .OrderByDescending(p => p.CreatedAt)
            .Select(p => new PagoResponse(
                p.Id, p.ServicioId, p.PedidoId, p.ClienteId,
                p.Monto, p.Metodo, p.Estado, p.ReferenciaExterna, p.CreatedAt))
            .ToList();

        return Ok(ApiResponse<List<PagoResponse>>.Ok(pagos));
    }

    [HttpPost("procesar")]
    public async Task<IActionResult> ProcesarPago([FromBody] ProcesarPagoRequest request)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);

        string[] metodosValidos = ["tarjeta", "pse", "nequi", "daviplata"];
        if (!metodosValidos.Contains(request.Metodo))
            return BadRequest(ApiResponse.Fail("Metodo de pago no soportado"));

        if ((request.ServicioId is null && request.PedidoId is null)
            || (request.ServicioId is not null && request.PedidoId is not null))
            return BadRequest(ApiResponse.Fail("Debes pagar un servicio o un pedido, no ambos"));

        var monto = 0m;

        if (request.ServicioId is { } servicioId)
        {
            var servicio = await serviciosService.GetServicioParaUsuarioAsync(servicioId, UserId);
            if (servicio is null || servicio.ClienteId != UserId)
                return NotFound(ApiResponse.Fail("Servicio no encontrado"));

            monto = servicio.TarifaTotal;
        }

        if (request.PedidoId is { } pedidoId)
        {
            var pedido = await shopService.GetPedidoByClienteAsync(pedidoId, UserId);
            if (pedido is null)
                return NotFound(ApiResponse.Fail("Pedido no encontrado"));

            monto = pedido.Total;
        }

        if (monto <= 0)
            return BadRequest(ApiResponse.Fail("El monto del pago debe ser mayor a cero"));

        // Integrar aqui la pasarela real elegida. Por ahora se simula como completado.
        var pago = new PagoEntity
        {
            ServicioId = request.ServicioId,
            PedidoId = request.PedidoId,
            ClienteId = UserId,
            Monto = monto,
            Metodo = request.Metodo,
            Estado = "completado",
            ReferenciaExterna = Guid.NewGuid().ToString()
        };

        var inserted = await supabase.AdminClient.From<PagoEntity>().Insert(pago);
        var p = inserted.Models.First();

        if (request.PedidoId is { } paidPedidoId)
            await shopService.MarcarPedidoPagadoAsync(paidPedidoId);

        return Ok(ApiResponse<object>.Ok(new
        {
            p.Id,
            p.Estado,
            p.Metodo,
            p.Monto,
            p.ReferenciaExterna,
            Mensaje = "Pago registrado. Falta conectar la pasarela real."
        }));
    }
}
