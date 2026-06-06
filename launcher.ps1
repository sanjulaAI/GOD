# GOD v1.2 - Black Panther Edition (5 buttons)

$global:RepoBase = "https://raw.githubusercontent.com/sanjulaAI/GOD/main"

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Re-launching as Administrator..." -ForegroundColor Yellow
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"irm $global:RepoBase/launcher.ps1 | iex`""
    exit
}

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

function Invoke-RemoteScript {
    param([string]$Path)
    try {
        $code = Invoke-RestMethod -Uri "$global:RepoBase/$Path" -UseBasicParsing
        Invoke-Expression $code
    } catch {
        [System.Windows.MessageBox]::Show("Failed: $Path`n$($_.Exception.Message)", "Error", "OK", "Error")
    }
}

function Get-Greeting {
    $h = (Get-Date).Hour
    if ($h -lt 12) { return "Good Morning, King" }
    if ($h -lt 17) { return "Good Afternoon, King" }
    if ($h -lt 21) { return "Good Evening, King" }
    return "Working Late, King"
}

$xamlString = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="GOD" Height="760" Width="1400"
        WindowStartupLocation="CenterScreen"
        Background="Black">
    <Window.Resources>
        <LinearGradientBrush x:Key="VibraniumBrush" StartPoint="0,0" EndPoint="1,1">
            <GradientStop Color="#A78BFA" Offset="0"/>
            <GradientStop Color="#7C3AED" Offset="0.5"/>
            <GradientStop Color="#C4B5FD" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="PantherAccent" StartPoint="0,0" EndPoint="1,0">
            <GradientStop Color="#7C3AED" Offset="0"/>
            <GradientStop Color="#A78BFA" Offset="0.5"/>
            <GradientStop Color="#7C3AED" Offset="1"/>
        </LinearGradientBrush>

        <LinearGradientBrush x:Key="MegaBrickBg" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#3D1F4F" Offset="0"/>
            <GradientStop Color="#1A0A24" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="MegaBrickHover" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#5D2F6F" Offset="0"/>
            <GradientStop Color="#2A1A34" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="WinTweaksBg" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#1F2F4F" Offset="0"/>
            <GradientStop Color="#0A1424" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="WinTweaksHover" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#2F4F6F" Offset="0"/>
            <GradientStop Color="#1A2434" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="FixMicBg" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#1F4F3F" Offset="0"/>
            <GradientStop Color="#0A2418" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="FixMicHover" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#2F6F5F" Offset="0"/>
            <GradientStop Color="#1A3424" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="FixSettingsBg" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#4F3F1F" Offset="0"/>
            <GradientStop Color="#241808" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="FixSettingsHover" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#6F5F2F" Offset="0"/>
            <GradientStop Color="#34281A" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="FixNvidiaBg" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#2F4F1F" Offset="0"/>
            <GradientStop Color="#1A2408" Offset="1"/>
        </LinearGradientBrush>
        <LinearGradientBrush x:Key="FixNvidiaHover" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#4F6F2F" Offset="0"/>
            <GradientStop Color="#28341A" Offset="1"/>
        </LinearGradientBrush>

        <Storyboard x:Key="ScanSweep" RepeatBehavior="Forever">
            <DoubleAnimation Storyboard.TargetProperty="(UIElement.RenderTransform).(TranslateTransform.X)" From="-300" To="1600" Duration="0:0:5"/>
        </Storyboard>

        <Style x:Key="BaseBrick" TargetType="Button">
            <Setter Property="Width" Value="220"/>
            <Setter Property="Height" Value="170"/>
            <Setter Property="Margin" Value="10"/>
            <Setter Property="BorderThickness" Value="2"/>
            <Setter Property="FontSize" Value="16"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="Cursor" Value="Hand"/>
        </Style>

        <Style x:Key="MegaBrick" TargetType="Button" BasedOn="{StaticResource BaseBrick}">
            <Setter Property="Background" Value="{StaticResource MegaBrickBg}"/>
            <Setter Property="Foreground" Value="#E8D5FF"/>
            <Setter Property="BorderBrush" Value="#7C3AED"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Name="OB" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12">
                            <Border.Effect><DropShadowEffect Color="#7C3AED" BlurRadius="20" ShadowDepth="0" Opacity="0.5"/></Border.Effect>
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" TextBlock.TextAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="OB" Property="Background" Value="{StaticResource MegaBrickHover}"/>
                                <Setter Property="BorderBrush" Value="#C4B5FD"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="WinTweaksBrick" TargetType="Button" BasedOn="{StaticResource BaseBrick}">
            <Setter Property="Background" Value="{StaticResource WinTweaksBg}"/>
            <Setter Property="Foreground" Value="#DBEAFE"/>
            <Setter Property="BorderBrush" Value="#3B82F6"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Name="OB" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12">
                            <Border.Effect><DropShadowEffect Color="#3B82F6" BlurRadius="20" ShadowDepth="0" Opacity="0.5"/></Border.Effect>
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" TextBlock.TextAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="OB" Property="Background" Value="{StaticResource WinTweaksHover}"/>
                                <Setter Property="BorderBrush" Value="#93C5FD"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="FixMicBrick" TargetType="Button" BasedOn="{StaticResource BaseBrick}">
            <Setter Property="Background" Value="{StaticResource FixMicBg}"/>
            <Setter Property="Foreground" Value="#D1FAE5"/>
            <Setter Property="BorderBrush" Value="#10B981"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Name="OB" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12">
                            <Border.Effect><DropShadowEffect Color="#10B981" BlurRadius="20" ShadowDepth="0" Opacity="0.5"/></Border.Effect>
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" TextBlock.TextAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="OB" Property="Background" Value="{StaticResource FixMicHover}"/>
                                <Setter Property="BorderBrush" Value="#6EE7B7"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="FixSettingsBrick" TargetType="Button" BasedOn="{StaticResource BaseBrick}">
            <Setter Property="Background" Value="{StaticResource FixSettingsBg}"/>
            <Setter Property="Foreground" Value="#FEF3C7"/>
            <Setter Property="BorderBrush" Value="#F59E0B"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Name="OB" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12">
                            <Border.Effect><DropShadowEffect Color="#F59E0B" BlurRadius="20" ShadowDepth="0" Opacity="0.5"/></Border.Effect>
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" TextBlock.TextAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="OB" Property="Background" Value="{StaticResource FixSettingsHover}"/>
                                <Setter Property="BorderBrush" Value="#FCD34D"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="FixNvidiaBrick" TargetType="Button" BasedOn="{StaticResource BaseBrick}">
            <Setter Property="Background" Value="{StaticResource FixNvidiaBg}"/>
            <Setter Property="Foreground" Value="#D9F99D"/>
            <Setter Property="BorderBrush" Value="#84CC16"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Name="OB" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12">
                            <Border.Effect><DropShadowEffect Color="#84CC16" BlurRadius="20" ShadowDepth="0" Opacity="0.5"/></Border.Effect>
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" TextBlock.TextAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="OB" Property="Background" Value="{StaticResource FixNvidiaHover}"/>
                                <Setter Property="BorderBrush" Value="#BEF264"/>
                                <Setter Property="Foreground" Value="#FFFFFF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid>
        <Grid.Background>
            <ImageBrush ImageSource="https://raw.githubusercontent.com/sanjulaAI/GOD/main/BLACK_PANTHER.jpg" Stretch="UniformToFill" Opacity="0.55"/>
        </Grid.Background>

        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="140"/>
        </Grid.RowDefinitions>

        <Grid Grid.Row="0" Margin="30,20,30,5">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <StackPanel Grid.Column="0" Orientation="Vertical">
                <TextBlock Text="G O D" FontSize="44" FontWeight="Light" Foreground="{StaticResource VibraniumBrush}" Margin="0,0,0,-4">
                    <TextBlock.Effect><DropShadowEffect Color="#7C3AED" BlurRadius="25" ShadowDepth="0" Opacity="0.8"/></TextBlock.Effect>
                </TextBlock>
                <TextBlock Name="GreetingText" Text="" FontSize="13" Foreground="#C4B5FD" Margin="3,4,0,0" FontStyle="Italic" FontFamily="Consolas">
                    <TextBlock.Effect><DropShadowEffect Color="#7C3AED" BlurRadius="10" ShadowDepth="0" Opacity="0.6"/></TextBlock.Effect>
                </TextBlock>
            </StackPanel>
            <StackPanel Grid.Column="1" Orientation="Vertical" HorizontalAlignment="Right">
                <TextBlock Name="ClockText" FontSize="32" FontWeight="Light" Foreground="{StaticResource VibraniumBrush}" TextAlignment="Right" FontFamily="Segoe UI Light">
                    <TextBlock.Effect><DropShadowEffect Color="#A78BFA" BlurRadius="20" ShadowDepth="0" Opacity="0.7"/></TextBlock.Effect>
                </TextBlock>
                <TextBlock Name="DateText" FontSize="11" Foreground="#A78BFA" TextAlignment="Right" Margin="0,2,2,0"/>
            </StackPanel>
        </Grid>

        <Grid Grid.Row="1" Margin="30,0,30,10" Height="2" ClipToBounds="True">
            <Rectangle Height="1" VerticalAlignment="Center" Fill="{StaticResource PantherAccent}">
                <Rectangle.Effect><DropShadowEffect Color="#7C3AED" BlurRadius="10" ShadowDepth="0" Opacity="0.8"/></Rectangle.Effect>
            </Rectangle>
            <Rectangle Width="200" Height="2" VerticalAlignment="Center" HorizontalAlignment="Left" Fill="#C4B5FD" Opacity="0.8">
                <Rectangle.RenderTransform><TranslateTransform X="-300"/></Rectangle.RenderTransform>
                <Rectangle.Effect><DropShadowEffect Color="#C4B5FD" BlurRadius="15" ShadowDepth="0" Opacity="1"/></Rectangle.Effect>
                <Rectangle.Triggers>
                    <EventTrigger RoutedEvent="Loaded"><BeginStoryboard Storyboard="{StaticResource ScanSweep}"/></EventTrigger>
                </Rectangle.Triggers>
            </Rectangle>
        </Grid>

        <Border Grid.Row="2" CornerRadius="12" Margin="30,10,30,10" HorizontalAlignment="Center" VerticalAlignment="Center">
            <Border.Background><SolidColorBrush Color="#000000" Opacity="0.4"/></Border.Background>
            <StackPanel Orientation="Vertical" Margin="20">
                <TextBlock Text="CHOOSE YOUR ACTION" Foreground="#A78BFA" FontSize="14" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,0,0,20" FontFamily="Consolas">
                    <TextBlock.Effect><DropShadowEffect Color="#7C3AED" BlurRadius="10" ShadowDepth="0" Opacity="0.6"/></TextBlock.Effect>
                </TextBlock>

                <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
                    <Button Name="MegaBtn" Style="{StaticResource MegaBrick}">
                        <StackPanel Orientation="Vertical">
                            <TextBlock Text="⚡" FontSize="32" HorizontalAlignment="Center" Foreground="#C4B5FD"/>
                            <TextBlock Text="MEGA BATCH" FontSize="15" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,8,0,0"/>
                            <TextBlock Text="1341 commands" FontSize="11" HorizontalAlignment="Center" Opacity="0.7" Margin="0,4,0,0"/>
                            <TextBlock Text="HIGH RISK" FontSize="10" HorizontalAlignment="Center" Foreground="#FF6B6B" Margin="0,2,0,0"/>
                        </StackPanel>
                    </Button>
                    <Button Name="WinTweaksBtn" Style="{StaticResource WinTweaksBrick}">
                        <StackPanel Orientation="Vertical">
                            <TextBlock Text="⚙" FontSize="32" HorizontalAlignment="Center" Foreground="#93C5FD"/>
                            <TextBlock Text="WIN TWEAKS" FontSize="15" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,8,0,0"/>
                            <TextBlock Text="Apply OR Revert" FontSize="11" HorizontalAlignment="Center" Opacity="0.7" Margin="0,4,0,0"/>
                            <TextBlock Text="reversible" FontSize="10" HorizontalAlignment="Center" Foreground="#86EFAC" Margin="0,2,0,0"/>
                        </StackPanel>
                    </Button>
                </StackPanel>

                <TextBlock Text="RECOVERY" Foreground="#F59E0B" FontSize="12" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,15,0,8" FontFamily="Consolas">
                    <TextBlock.Effect><DropShadowEffect Color="#F59E0B" BlurRadius="8" ShadowDepth="0" Opacity="0.5"/></TextBlock.Effect>
                </TextBlock>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
                    <Button Name="FixSettingsBtn" Style="{StaticResource FixSettingsBrick}">
                        <StackPanel Orientation="Vertical">
                            <TextBlock Text="🔧" FontSize="32" HorizontalAlignment="Center" Foreground="#FCD34D"/>
                            <TextBlock Text="FIX SETTINGS" FontSize="15" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,8,0,0"/>
                            <TextBlock Text="Network + Printers" FontSize="11" HorizontalAlignment="Center" Opacity="0.7" Margin="0,4,0,0"/>
                            <TextBlock Text="recovery" FontSize="10" HorizontalAlignment="Center" Foreground="#FCD34D" Margin="0,2,0,0"/>
                        </StackPanel>
                    </Button>
                    <Button Name="FixNvidiaBtn" Style="{StaticResource FixNvidiaBrick}">
                        <StackPanel Orientation="Vertical">
                            <TextBlock Text="🎮" FontSize="32" HorizontalAlignment="Center" Foreground="#BEF264"/>
                            <TextBlock Text="FIX NVIDIA" FontSize="15" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,8,0,0"/>
                            <TextBlock Text="Control Panel" FontSize="11" HorizontalAlignment="Center" Opacity="0.7" Margin="0,4,0,0"/>
                            <TextBlock Text="recovery" FontSize="10" HorizontalAlignment="Center" Foreground="#BEF264" Margin="0,2,0,0"/>
                        </StackPanel>
                    </Button>
                    <Button Name="FixMicBtn" Style="{StaticResource FixMicBrick}">
                        <StackPanel Orientation="Vertical">
                            <TextBlock Text="🎤" FontSize="32" HorizontalAlignment="Center" Foreground="#6EE7B7"/>
                            <TextBlock Text="FIX MIC" FontSize="15" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,8,0,0"/>
                            <TextBlock Text="Restore access" FontSize="11" HorizontalAlignment="Center" Opacity="0.7" Margin="0,4,0,0"/>
                            <TextBlock Text="safe" FontSize="10" HorizontalAlignment="Center" Foreground="#86EFAC" Margin="0,2,0,0"/>
                        </StackPanel>
                    </Button>
                </StackPanel>
            </StackPanel>
        </Border>

        <Border Grid.Row="3" Margin="30,5,30,20" CornerRadius="10">
            <Border.Background><SolidColorBrush Color="#000000" Opacity="0.75"/></Border.Background>
            <Border.BorderBrush><SolidColorBrush Color="#7C3AED" Opacity="0.4"/></Border.BorderBrush>
            <Border.BorderThickness>1</Border.BorderThickness>
            <ScrollViewer VerticalScrollBarVisibility="Auto">
                <TextBox Name="LogBox" Background="Transparent" Foreground="#C4B5FD" FontFamily="Consolas" FontSize="11" BorderThickness="0" IsReadOnly="True" TextWrapping="Wrap" Padding="15" Text=""/>
            </ScrollViewer>
        </Border>
    </Grid>
</Window>
'@

$stringReader = New-Object System.IO.StringReader $xamlString
$xmlReader = [System.Xml.XmlReader]::Create($stringReader)
$window = [Windows.Markup.XamlReader]::Load($xmlReader)

$MegaBtn        = $window.FindName("MegaBtn")
$WinTweaksBtn   = $window.FindName("WinTweaksBtn")
$FixMicBtn      = $window.FindName("FixMicBtn")
$FixSettingsBtn = $window.FindName("FixSettingsBtn")
$FixNvidiaBtn   = $window.FindName("FixNvidiaBtn")
$LogBox         = $window.FindName("LogBox")
$ClockText      = $window.FindName("ClockText")
$DateText       = $window.FindName("DateText")
$GreetingText   = $window.FindName("GreetingText")

$fullGreeting = "$($env:USERNAME.ToUpper()) :: $(Get-Greeting)"
$global:typeIndex = 0
$typeTimer = New-Object System.Windows.Threading.DispatcherTimer
$typeTimer.Interval = [TimeSpan]::FromMilliseconds(50)
$typeTimer.Add_Tick({
    if ($global:typeIndex -le $fullGreeting.Length) {
        $GreetingText.Text = $fullGreeting.Substring(0, $global:typeIndex) + "_"
        $global:typeIndex++
    } else { $GreetingText.Text = $fullGreeting; $typeTimer.Stop() }
})
$typeTimer.Start()

$bootLines = @(
    "// GOD v1.2 INITIALIZING...",
    "// WAKANDA PROTOCOL ENGAGED",
    "// VIBRANIUM CORE ONLINE",
    "// $($env:USERNAME.ToUpper()) AUTHENTICATED",
    "// 5 PROTOCOLS READY",
    "// AWAITING COMMAND, KING."
)
$global:bootIndex = 0
$bootTimer = New-Object System.Windows.Threading.DispatcherTimer
$bootTimer.Interval = [TimeSpan]::FromMilliseconds(220)
$bootTimer.Add_Tick({
    if ($global:bootIndex -lt $bootLines.Count) {
        if ($global:bootIndex -gt 0) { $LogBox.AppendText("`n") }
        $LogBox.AppendText($bootLines[$global:bootIndex])
        $global:bootIndex++
    } else { $bootTimer.Stop() }
})
$bootTimer.Start()

$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(1)
$timer.Add_Tick({
    $ClockText.Text = Get-Date -Format "HH:mm:ss"
    $DateText.Text  = (Get-Date -Format "dddd, MMM dd yyyy").ToUpper()
})
$timer.Start()
$ClockText.Text = Get-Date -Format "HH:mm:ss"
$DateText.Text  = (Get-Date -Format "dddd, MMM dd yyyy").ToUpper()

$MegaBtn.Add_Click({        $LogBox.AppendText("`n// MEGA BATCH selected");   Invoke-RemoteScript "scripts/custom-megakit.ps1" })
$WinTweaksBtn.Add_Click({   $LogBox.AppendText("`n// WIN TWEAKS selected");   Invoke-RemoteScript "scripts/custom-wintweaks.ps1" })
$FixMicBtn.Add_Click({      $LogBox.AppendText("`n// FIX MIC selected");      Invoke-RemoteScript "scripts/custom-fixmic.ps1" })
$FixSettingsBtn.Add_Click({ $LogBox.AppendText("`n// FIX SETTINGS selected"); Invoke-RemoteScript "scripts/custom-fix-network-printers.ps1" })
$FixNvidiaBtn.Add_Click({   $LogBox.AppendText("`n// FIX NVIDIA selected");   Invoke-RemoteScript "scripts/custom-fix-nvidia.ps1" })

$window.Add_Closed({
    $timer.Stop()
    if ($typeTimer) { $typeTimer.Stop() }
    if ($bootTimer) { $bootTimer.Stop() }
})
$window.ShowDialog() | Out-Null
