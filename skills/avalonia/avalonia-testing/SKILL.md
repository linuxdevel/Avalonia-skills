---
name: avalonia-testing
description: Use when writing tests for Avalonia apps — headless UI testing, ViewModel unit tests, UI automation, or setting up the Avalonia test infrastructure.
---
# Avalonia Testing

## Overview
Two testing approaches: ViewModel unit tests (no Avalonia needed, plain xUnit/NUnit), and headless UI tests using `Avalonia.Headless` (renders without a display).

## ViewModel Unit Tests (No UI)
No special setup needed — ViewModels are plain C# classes:
```csharp
[Fact]
public void Name_Change_RaisesPropertyChanged()
{
    var vm = new MainViewModel();
    var raised = new List<string?>();
    vm.PropertyChanged += (_, e) => raised.Add(e.PropertyName);

    vm.Name = "Alice";

    Assert.Contains(nameof(vm.Name), raised);
    Assert.Equal("Alice", vm.Name);
}

[Fact]
public async Task SaveCommand_WhenNameEmpty_CannotExecute()
{
    var vm = new MainViewModel { Name = "" };
    Assert.False(vm.SaveCommand.CanExecute(null));
}
```

## Headless Testing Setup
NuGet packages (same version as `Avalonia`):
- `Avalonia.Headless`
- `Avalonia.Headless.XUnit` (or `Avalonia.Headless.NUnit`)
- `Avalonia.Themes.Fluent` (controls need a theme)
- `Avalonia.Skia` (real rendering for screenshots)
- `Avalonia.HarfBuzz` (**12.0+**; omit on 11.x)

Test framework: **12.0+ requires xUnit v3 / NUnit 4** (`Avalonia.Headless.XUnit` 12.1.4 depends on `xunit.v3.extensibility.core`). **(11.x)** xUnit v2 / NUnit 3.

```csharp
// Assembly-level attribute (AssemblyInfo.cs or top of test file)
[assembly: AvaloniaTestApplication(typeof(TestAppBuilder))]

public class TestAppBuilder
{
    public static AppBuilder BuildAvaloniaApp()
        => AppBuilder.Configure<App>()
            .UseSkia()
            .UseHarfBuzz() // 12.0+; omit on 11.x
            .UseHeadless(new AvaloniaHeadlessPlatformOptions { UseHeadlessDrawing = false });
}
```
`CaptureRenderedFrame()` requires Skia with `UseHeadlessDrawing = false`. The lightweight `UseHeadlessDrawing = true` backend is suitable for tests that do not capture screenshots. Avalonia 12 also requires `UseHarfBuzz()` when configuring Skia explicitly. On Avalonia 11.x, omit both the `Avalonia.HarfBuzz` package and the `.UseHarfBuzz()` call.

Optional isolation: `[assembly: AvaloniaTestIsolation(AvaloniaTestIsolationLevel.PerAssembly)]` (default `PerTest` recreates Application + Dispatcher; PerAssembly shares state, no concurrent tests). Use `[AvaloniaTheory]` instead of `[Theory]`.

## Writing Headless Tests (xUnit)
```csharp
public class MainWindowTests
{
    [AvaloniaFact]
    public void Button_Click_UpdatesViewModel()
    {
        var window = new MainWindow();
        var vm = new MainViewModel();
        window.DataContext = vm;
        window.Show();

        var button = window.FindControl<Button>("SaveButton")!;
        button.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));

        Assert.True(vm.SaveWasCalled);
    }

    [AvaloniaFact]
    public async Task TextBox_Input_UpdatesBinding()
    {
        var window = new MainWindow();
        window.DataContext = new MainViewModel();
        window.Show();

        var textBox = window.FindControl<TextBox>("NameBox")!;
        textBox.Focus();
        window.KeyTextInput("Hello"); // goes to the focused control

        await Task.Delay(50); // allow binding to propagate
        Assert.Equal("Hello", ((MainViewModel)window.DataContext!).Name);
    }
}
```

## Finding Controls
```csharp
// By name (x:Name)
var btn = window.FindControl<Button>("MyButton");

// By type (first match)
var textBox = window.FindDescendantOfType<TextBox>();

// All of type
var allButtons = window.GetVisualDescendants().OfType<Button>();
```

## Simulating Input
```csharp
// Keyboard
window.KeyPressQwerty(PhysicalKey.Enter, RawInputModifiers.None);
window.KeyTextInput("Hello");

// Mouse/Pointer
window.MouseDown(new Point(100, 50), MouseButton.Left);
window.MouseMove(new Point(150, 50));
window.MouseUp(new Point(150, 50), MouseButton.Left);

// DPI / render scaling (12.0+; no equivalent in 11.x)
window.SetRenderScaling(2.0);
```

## Screenshot Testing
```csharp
[AvaloniaFact]
public void Window_RendersCorrectly()
{
    var window = new MainWindow();
    window.Show();

    // Capture frame as bitmap
    var bitmap = window.CaptureRenderedFrame()!;
    // Compare or save for regression
    bitmap.Save("snapshot.png");
}
```

## Testing with NUnit
```csharp
[TestFixture]
public class Tests
{
    [AvaloniaTest]  // instead of [Test]
    public void MyTest() { }
}
```

## Community Testing Libraries

| Library | NuGet | Purpose |
|---|---|---|
| Verify.Avalonia | `Verify.Avalonia` | Extends Verify for snapshot/approval testing of Avalonia UI |

### Snapshot Testing with Verify.Avalonia
```csharp
[AvaloniaFact]
public async Task Window_MatchesSnapshot()
{
    var window = new MainWindow();
    window.Show();

    await Verify(window); // saves .verified.png on first run, diffs on subsequent
}
```
Requires: `Verify.Avalonia` + `Verify.Xunit` (or NUnit variant).
On first run, creates a `.verified.png` baseline. Subsequent runs diff against it — fails on visual regression.

## Common Mistakes
- 12.x project still on xUnit v2 / NUnit 3 — Headless packages need xUnit v3 / NUnit 4
- Missing `[assembly: AvaloniaTestApplication]` — headless renderer not initialized, NullReferenceException
- Using `[Fact]` instead of `[AvaloniaFact]` for UI tests — no Avalonia dispatcher, random failures
- Forgetting `window.Show()` before interacting — controls not attached to visual tree
- Testing bindings synchronously — bindings may be async, add small delay or use `Dispatcher.UIThread.RunJobs()`
