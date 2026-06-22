using alisveris_backend.Entities;
using Microsoft.AspNetCore.Mvc;
using System.Threading.Tasks;
using alisveris_backend.Data;

[Route("api/[controller]")] 

[ApiController]
public class ProductViewsController : ControllerBase
{
    private readonly AppDbContext _context; 

    public ProductViewsController(AppDbContext context)
    {
        _context = context;
    }

    [HttpPost("add")]
    public async Task<IActionResult> AddView(int userId, int productId)
    {
        var existingView = _context.ProductViews
            .FirstOrDefault(v => v.UserId == userId && v.ProductId == productId);

        if (existingView == null)
        {
            var newView = new ProductView
            {
                UserId = userId,
                ProductId = productId,
                ViewedAt = System.DateTime.Now
            };

            _context.ProductViews.Add(newView);
            await _context.SaveChangesAsync();
        }

        return Ok(new { message = "Görüntülenme başarıyla kaydedildi." });
    }
}