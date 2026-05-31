using Fapanese.Services.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Fapanese.Controllers.Mvc
{
    // NOTE: No [Authorize] here — MVC views are HTML shells loaded by browser.
    // JWT token lives in localStorage so browser cannot send it as a cookie.
    // Each view's JS checks getUser() / role and redirects if unauthorized.
    // The actual data comes from API endpoints which DO enforce [Authorize].
    [Authorize(Roles = "ROLE_ADMIN")]
    public class AdminController : Controller
    {
        private readonly IUserService _userService;
        private readonly ICourseService _courseService;
        private readonly ILogger<AdminController> _logger;

        public AdminController(
            IUserService userService,
            ICourseService courseService,
            ILogger<AdminController> logger)
        {
            _userService = userService;
            _courseService = courseService;
            _logger = logger;
        }

        public async Task<IActionResult> Dashboard()
        {
            try
            {
                var users = await _userService.GetAllAsync();
                var courses = await _courseService.GetAllAsync();

                var model = new AdminDashboardViewModel
                {
                    TotalUsers = users.Count,
                    TotalCourses = courses.Count,
                    TotalStudents = users.Count(u => u.Roles.Contains("STUDENT")),
                    TotalLecturers = users.Count(u => u.Roles.Contains("LECTURER"))
                };

                return View(model);
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error loading admin dashboard: {ex.Message}");
                return View(new AdminDashboardViewModel());
            }
        }

        public async Task<IActionResult> Students()
        {
            try
            {
                var users = await _userService.GetAllAsync();
                var students = users.Where(u => u.Roles.Contains("STUDENT")).ToList();
                return View(students);
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error loading students: {ex.Message}");
                return View(new List<Fapanese.Models.DTOs.Response.UserResponse>());
            }
        }

        public async Task<IActionResult> Lecturers()
        {
            try
            {
                var users = await _userService.GetAllAsync();
                var lecturers = users.Where(u => u.Roles.Contains("LECTURER")).ToList();
                return View(lecturers);
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error loading lecturers: {ex.Message}");
                return View(new List<Fapanese.Models.DTOs.Response.UserResponse>());
            }
        }

        public async Task<IActionResult> Courses()
        {
            try
            {
                var courses = await _courseService.GetAllAsync();
                return View(courses);
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error loading courses: {ex.Message}");
                return View(new List<Fapanese.Models.DTOs.Response.CourseResponse>());
            }
        }

        // Grammar management page
        public IActionResult Grammar() => View();

        // Vocabulary management page
        public IActionResult Vocabulary() => View();

        // LessonParts management page
        public IActionResult LessonParts() => View();

        // Class management page
        public IActionResult Classes() => View();

        // Overview exam management page
        public IActionResult Exams() => View();

        [HttpPost]
        public async Task<IActionResult> ActivateUser(Guid userId)
        {
            try
            {
                await _userService.UpdateStatusAsync(userId.ToString(), 3); // 3 = Active
                TempData["Success"] = "K\u00edch ho\u1ea1t ng\u01b0\u1eddi d\u00f9ng th\u00e0nh c\u00f4ng!";
                return RedirectToAction("Students");
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error activating user: {ex.Message}");
                TempData["Error"] = "L\u1ed7i k\u00edch ho\u1ea1t ng\u01b0\u1eddi d\u00f9ng.";
                return RedirectToAction("Students");
            }
        }

        [HttpPost]
        public async Task<IActionResult> DeactivateUser(Guid userId)
        {
            try
            {
                await _userService.DeleteAsync(userId);
                TempData["Success"] = "V\u00f4 hi\u1ec7u h\u00f3a ng\u01b0\u1eddi d\u00f9ng th\u00e0nh c\u00f4ng!";
                return RedirectToAction("Students");
            }
            catch (Exception ex)
            {
                _logger.LogError($"Error deactivating user: {ex.Message}");
                TempData["Error"] = "L\u1ed7i v\u00f4 hi\u1ec7u h\u00f3a ng\u01b0\u1eddi d\u00f9ng.";
                return RedirectToAction("Students");
            }
        }
    }

    public class AdminDashboardViewModel
    {
        public int TotalUsers { get; set; }
        public int TotalCourses { get; set; }
        public int TotalStudents { get; set; }
        public int TotalLecturers { get; set; }
    }
}
