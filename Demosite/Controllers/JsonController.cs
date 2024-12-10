using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore.Metadata.Internal;

namespace Demosite.Controllers;

[Route("{controller}/{action=Index}")]
public class JsonController : Controller
{
    [HttpGet]
    public IActionResult Index()
    {
        return Ok(new { Message = "Test" });
    }

}
