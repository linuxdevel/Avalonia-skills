---
name: avalonia-graphics-animation
description: Use when working with Avalonia brushes, transforms, geometry, clipping, animations, transitions, or bitmap effects. Covers SolidColorBrush, LinearGradientBrush, RadialGradientBrush, ConicGradientBrush, ImageBrush, VisualBrush, RenderTransform, shapes, Path geometry, clipping, BoxShadow, keyframe Animation class, property Transitions, and page transitions.
---
# Avalonia Graphics & Animation

## Overview
Avalonia renders via Skia (the only built-in renderer in 12; Direct2D1 was removed). All visual effects are cross-platform. Animations use keyframe `Animation` class or property `Transitions`.

## Brushes

| Brush | XAML | Use |
|---|---|---|
| SolidColorBrush | `"#FF5722"` or `"Red"` | Solid fill/stroke |
| LinearGradientBrush | `<LinearGradientBrush>` | Linear gradient |
| RadialGradientBrush | `<RadialGradientBrush>` | Radial gradient |
| ConicGradientBrush | `<ConicGradientBrush>` | Conic gradient |
| ImageBrush | `<ImageBrush>` | Tiled/stretched image fill |
| VisualBrush | `<VisualBrush>` | Render control as brush |

```xml
<Rectangle Width="200" Height="100">
    <Rectangle.Fill>
        <LinearGradientBrush StartPoint="0%,0%" EndPoint="100%,100%">
            <GradientStop Color="#FF5722" Offset="0"/>
            <GradientStop Color="#9C27B0" Offset="1"/>
        </LinearGradientBrush>
    </Rectangle.Fill>
</Rectangle>
```

```xml
<Rectangle Width="200" Height="200">
    <Rectangle.Fill>
        <RadialGradientBrush GradientOrigin="50%,50%" RadiusX="50%" RadiusY="50%">
            <GradientStop Color="Yellow" Offset="0"/>
            <GradientStop Color="Red" Offset="1"/>
        </RadialGradientBrush>
    </Rectangle.Fill>
</Rectangle>
```

`RadialGradientBrush.Radius` was removed in 12 — use `RadiusX`/`RadiusY` (12.0+). (11.x: `Radius="50%"`.)

Opacity shorthand: `Opacity="0.5"` on any control (applies to whole subtree).

## Transforms

```xml
<Rectangle RenderTransform="rotate(45deg)" Width="100" Height="100"/>
```

```xml
<Rectangle>
    <Rectangle.RenderTransform>
        <TransformGroup>
            <RotateTransform Angle="45"/>
            <ScaleTransform ScaleX="1.5" ScaleY="1.5"/>
            <TranslateTransform X="20" Y="10"/>
            <SkewTransform AngleX="10"/>
        </TransformGroup>
    </Rectangle.RenderTransform>
</Rectangle>
```

`RenderTransformOrigin="0.5,0.5"` — pivot point (0–1 relative to control bounds).

String shorthand syntax: `rotate(45deg)`, `scale(1.5,1.5)`, `translate(20px,10px)`, `skew(10deg,0deg)`, `matrix(a,b,c,d,e,f)`. Every nonzero angle needs a unit (`deg`, `rad`, `grad` or `turn`), and every nonzero `translate` value needs `px`.

## Geometry / Shapes

Shapes (draw themselves): `Rectangle`, `Ellipse`, `Line`, `Polyline`, `Polygon`, `Path`

```xml
<Path Fill="CornflowerBlue" Stroke="Navy" StrokeThickness="2"
      Data="M 50,0 L 100,100 L 0,100 Z"/>
<Ellipse Fill="Red" Width="80" Height="60"/>
<Line StartPoint="0,0" EndPoint="100,100" Stroke="Black" StrokeThickness="2"/>
```

Geometry (reusable shape data): `EllipseGeometry`, `RectangleGeometry`, `PathGeometry`, `CombinedGeometry`, `GeometryGroup`

```xml
<Path>
    <Path.Data>
        <CombinedGeometry GeometryCombineMode="Xor">
            <CombinedGeometry.Geometry1>
                <EllipseGeometry Center="50,50" RadiusX="50" RadiusY="50"/>
            </CombinedGeometry.Geometry1>
            <CombinedGeometry.Geometry2>
                <EllipseGeometry Center="80,50" RadiusX="50" RadiusY="50"/>
            </CombinedGeometry.Geometry2>
        </CombinedGeometry>
    </Path.Data>
</Path>
```

## Clipping

```xml
<Border ClipToBounds="True" CornerRadius="8">
    <Image Source="..." Stretch="UniformToFill"/>
</Border>
```

Custom clip geometry:
```xml
<Rectangle Width="100" Height="100" Fill="Red">
    <Rectangle.Clip>
        <EllipseGeometry Center="50,50" RadiusX="50" RadiusY="50"/>
    </Rectangle.Clip>
</Rectangle>
```

## Shadows

`BoxShadow` only on `Border`:
```xml
<Border BoxShadow="0 4 8 0 #40000000" CornerRadius="8" Background="White">
    <TextBlock Text="Shadowed"/>
</Border>
```

Multiple shadows:
```xml
<Border BoxShadow="0 2 4 0 #20000000, 0 8 16 0 #10000000" CornerRadius="8"/>
```

Format: `offsetX offsetY blur spread color [inset]`

## Animations (Keyframe)

```xml
<Window.Styles>
    <Style Selector="Button.spin">
        <Style.Animations>
            <Animation Duration="0:0:1" IterationCount="INFINITE" PlaybackDirection="Normal">
                <KeyFrame Cue="0%">
                    <Setter Property="RenderTransform" Value="rotate(0deg)"/>
                </KeyFrame>
                <KeyFrame Cue="100%">
                    <Setter Property="RenderTransform" Value="rotate(360deg)"/>
                </KeyFrame>
            </Animation>
        </Style.Animations>
    </Style>
</Window.Styles>
```

Animation with easing and delay:
```xml
<Animation Duration="0:0:0.5" Delay="0:0:0.1" FillMode="Forward" Easing="CubicEaseOut">
    <KeyFrame Cue="0%">
        <Setter Property="Opacity" Value="0"/>
        <Setter Property="RenderTransform" Value="translateY(-20px)"/>
    </KeyFrame>
    <KeyFrame Cue="100%">
        <Setter Property="Opacity" Value="1"/>
        <Setter Property="RenderTransform" Value="translateY(0)"/>
    </KeyFrame>
</Animation>
```

| Property | Values |
|---|---|
| `Duration` | `h:m:s` format |
| `Delay` | `h:m:s` format |
| `IterationCount` | number or `INFINITE` |
| `PlaybackDirection` | `Normal` / `Reverse` / `Alternate` / `AlternateReverse` |
| `FillMode` | `None` / `Forward` / `Backward` / `Both` |
| `Easing` | `LinearEasing`, `CubicEaseIn/Out/InOut`, `BounceEaseOut`, `SplineEasing`, etc. |
| `PlaybackBehavior` (12.0+) | `Auto` / `Always` / `OnlyIfVisible` — see below |

Trigger animation from code:
```csharp
var animation = new Animation
{
    Duration = TimeSpan.FromSeconds(0.3),
    FillMode = FillMode.Forward,
    Children =
    {
        new KeyFrame { Cue = Cue.Parse("0%"), Setters = { new Setter(OpacityProperty, 0.0) } },
        new KeyFrame { Cue = Cue.Parse("100%"), Setters = { new Setter(OpacityProperty, 1.0) } }
    }
};
await animation.RunAsync(myControl);
```

**(12.0+)** Style animations no longer tick while the control is hidden (`IsVisible=false` / not in the visual tree). To keep them running set `PlaybackBehavior="Always"` on the `Animation`:
```xml
<Animation Duration="0:0:1" IterationCount="INFINITE" PlaybackBehavior="Always"> ... </Animation>
```

Easing/animator renames (12.0+): `CubicBezierEasing` → `SplineEasing` (custom cubic-bezier curve); `CustomAnimatorBase`/`CustomAnimatorBase<T>` → `InterpolatingAnimator<T>` for custom animators. (11.x: the old names, obsolete in late 11.x, removed in 12.)

## Transitions (Property Change)

Smooth property changes on value set:
```xml
<Border Background="Blue">
    <Border.Transitions>
        <Transitions>
            <BrushTransition Property="Background" Duration="0:0:0.3"/>
            <DoubleTransition Property="Opacity" Duration="0:0:0.2" Easing="CubicEaseOut"/>
            <TransformOperationsTransition Property="RenderTransform" Duration="0:0:0.3"/>
        </Transitions>
    </Border.Transitions>
</Border>
```

| Transition Type | Property Types |
|---|---|
| `BrushTransition` | `IBrush` |
| `ColorTransition` | `Color` |
| `DoubleTransition` | `double` |
| `FloatTransition` | `float` |
| `IntegerTransition` | `int` |
| `PointTransition` | `Point` |
| `SizeTransition` | `Size` |
| `ThicknessTransition` | `Thickness` |
| `TransformOperationsTransition` | `ITransform` / string transform |
| `VectorTransition` | `Vector` |

In styles (apply to all matching controls):
```xml
<Style Selector="Button">
    <Setter Property="Transitions">
        <Transitions>
            <DoubleTransition Property="Opacity" Duration="0:0:0.15"/>
        </Transitions>
    </Setter>
</Style>
```

## Text Rendering & Letter Spacing (12.0+)

```xml
<TextBlock Text="Spaced" TextElement.LetterSpacing="2" />   <!-- inherited attached property; TextBlock LetterSpacing="2" still works in XAML -->
<Panel TextOptions.TextRenderingMode="Antialias" />
```
| 11.x | 12.0+ |
|---|---|
| `RenderOptions.TextRenderingMode` | `TextOptions.TextRenderingMode` (`TextOptions` also has `TextHintingMode`, `BaselinePixelAlignment`) |
| `TextBlock.LetterSpacingProperty` (C#) | `TextElement.LetterSpacingProperty` |

## Backdrop Effects (12.2+)

`BackdropEffect` applies an effect to everything that is drawn **behind** the element. `Effect` changes the element itself.

```xml
<Border BackdropEffect="blur(20)" Background="#80FFFFFF" CornerRadius="12" Padding="20">
    <TextBlock Text="Frosted panel"/>
</Border>
```

`BackdropEffectBoundsSource` is `Layout` or `Subtree`. `BackdropEffectCache` is `Default`, `Retained` (keeps a snapshot) or `Volatile` (reads the background on every draw).

**Older versions:** there is no equivalent for one element. Use a semi-transparent `Background`. For a whole window, use `TransparencyLevelHint` with `ExperimentalAcrylicBorder`.

## Custom Drawing & Composition (12.0+ changes)

- `DrawingContext.PushPreTransform` / `PushPostTransform` / `PushTransformContainer` removed → `context.PushTransform(matrix)`.
- `CompositionVisual.Translation` added (12.0+) for compositor-driven offset animations without a layout pass.

## Rendering Performance (12.1+)

- Stencil buffers on by default (more clipping hardware-accelerated).
- Multiple dirty-rect clipping off by default (cheaper than clipping on discrete GPUs).
- X11 (and Windows with non-`WinUIComposition` render modes) renders at monitor refresh rate, not capped at 60 FPS. Time-based animations are unaffected; CPU/GPU use may rise.

## Page Transitions (Carousel/Navigation)

```xml
<Carousel.PageTransition>
    <PageSlide Duration="0:0:0.35" Orientation="Horizontal"/>
</Carousel.PageTransition>
```

```xml
<Carousel.PageTransition>
    <CrossFade Duration="0:0:0.25"/>
</Carousel.PageTransition>
```

Composite:
```xml
<Carousel.PageTransition>
    <CompositePageTransition>
        <PageSlide Duration="0:0:0.3" Orientation="Horizontal"/>
        <CrossFade Duration="0:0:0.3"/>
    </CompositePageTransition>
</Carousel.PageTransition>
```

## Community Graphics Libraries

| Library | NuGet | Purpose |
|---|---|---|
| Svg.Skia | `Svg.Controls.Skia.Avalonia` | SVG rendering in Avalonia via Skia |
| LiveCharts2 | `LiveChartsCore.SkiaSharpView.Avalonia` | Animated, interactive charts and gauges |
| ScottPlot | `ScottPlot.Avalonia` | Fast data plotting |
| OxyPlot | `OxyPlot.Avalonia` | Scientific plotting |
| PanAndZoom | `PanAndZoom` | Pan/zoom container with Skia backend |
| Aura3D | GitHub: CeSun/Aura3D | Lightweight 3D rendering control |
| AvaloniaGraphControl | `AvaloniaGraphControl` | Auto-layout graph panel (Microsoft MSAGL) |
| Core2D | GitHub: wieslawsoltes/Core2D | 2D diagram editor library |

### SVG in Avalonia
```xml
<!-- NuGet: Svg.Controls.Skia.Avalonia -->
<Image xmlns:svg="using:Avalonia.Svg.Skia">
    <Image.Source>
        <svg:SvgImage Source="avares://MyApp/Assets/icon.svg"/>
    </Image.Source>
</Image>
```
Or use the `svg:Svg` control from the same package: `<svg:Svg Path="avares://MyApp/Assets/icon.svg"/>`.

## Common Mistakes

- **Transitions only fire on property changes** — not on initial value set; hardcoded initial value + Transition won't animate on load
- **Missing unit in a transform string** — `rotate(45)` and `translate(20,10)` throw `FormatException`; write `rotate(45deg)` and `translate(20px,10px)`
- **`BoxShadow` only on `Border`** — not on arbitrary controls like `Grid` or `StackPanel`
- **Hidden control, animation frozen (12.0+)** — set `PlaybackBehavior="Always"`
- **Animation `Cue` must be percent string** — `"0%"` and `"100%"`, not `0` or `1.0`
- **`FillMode="None"` (default) reverts after animation** — use `FillMode="Forward"` to hold end state
- **`IterationCount="INFINITE"` is all caps** — `Infinite` or `infinite` won't parse
