using System.Security.Cryptography;
using System.Text;
namespace StreakWatchV1000;
internal static class SecretProtection {
 public static string Protect(string text) => "dpapi:" + Convert.ToBase64String(ProtectedData.Protect(Encoding.UTF8.GetBytes(text), null, DataProtectionScope.CurrentUser));
 public static string Read(string path) { var text = File.ReadAllText(path); return text.StartsWith("dpapi:") ? Encoding.UTF8.GetString(ProtectedData.Unprotect(Convert.FromBase64String(text[6..]), null, DataProtectionScope.CurrentUser)) : text; }
}
