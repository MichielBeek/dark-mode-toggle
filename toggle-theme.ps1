# toggle-theme.ps1
# Flips Windows between dark and light mode for apps (Chrome follows this
# when its Appearance > Mode setting is "Device"). The taskbar is left alone.

$key  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$name = 'AppsUseLightTheme'   # 1 = light, 0 = dark

# Read the current setting (treat "missing" as light, the Windows default).
$current = (Get-ItemProperty -Path $key -Name $name -ErrorAction SilentlyContinue).$name
if ($null -eq $current) { $current = 1 }

# Flip it.
$new = if ($current -eq 1) { 0 } else { 1 }
Set-ItemProperty -Path $key -Name $name -Value $new -Type DWord

# Tell open apps the theme changed, so they update right away.
Add-Type -Namespace Win32 -Name Native -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Auto)]
public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, UIntPtr wParam,
    string lParam, uint fuFlags, uint uTimeout, out UIntPtr lpdwResult);
'@
$result = [UIntPtr]::Zero
[Win32.Native]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero,
    'ImmersiveColorSet', 2, 1000, [ref]$result) | Out-Null
