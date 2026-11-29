using Microsoft.AspNetCore.Mvc;

namespace Jamal.Api.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
public sealed class PreviewController : ControllerBase
{
    [HttpGet]
    public IActionResult Get() => Ok(new
    {
        application = "Jamal & Brothers",
        environment = "preview",
        modules = new[]
        {
            "Accounting", "Accounts Receivable", "Accounts Payable",
            "Inventory", "Batch/Expiry", "FEFO", "Purchasing",
            "Sales", "CRM", "Pakistan Tax"
        }
    });
}
