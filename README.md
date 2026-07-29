# T89C 地磁场模型 (Fortran)

一个基于 Fortran 的地球磁场计算程序，包含 **IGRF-14 主磁场模型** 和 **T89c 磁层经验模型**。

## 文件结构

| 文件 | 说明 |
|------|------|
| `igrf_t89c.f90` | IGRF-14 球谐展开模块，计算地球主磁场（截至 2025.0 系数） |
| `t89c.f90` | Tsyganenko 1989c (T89c) 磁层经验模型，包含环电流、尾电流、闭合电流、Chapman-Ferraro 电流等模块 |
| `demo.f90` | 演示程序，包含 4 个典型测试场景和 Kp 指数对比 |
| `README.md` | 项目说明文档（本文件） |
| `.gitignore` | Git 忽略规则 |

## 功能特点

- **IGRF-14 主磁场**：使用 Schmidt 半归一化缔合勒让德函数，支持 n_max ≤ 13 阶展开
- **T89c 磁层模型**：
  - 环电流 (Ring Current)
  - 尾电流 (Tail Current)
  - 闭合电流 (Closure Currents)
  - 磁层顶 Chapman-Ferraro 感应电流
- **坐标转换**：支持 ECEF ↔ GEO ↔ GEI ↔ GSE ↔ GSW(GSM) ↔ SM 的全链路转换
- **倾角调制**：T89c 模型支持地磁倾角（dipole tilt）对电流系统的调制

## 快速开始

### 编译

```bash
gfortran -O2 -o t89c_demo igrf_t89c.f90 t89c.f90 demo.f90
```

### 运行

```bash
./t89c_demo
```

### 预期输出

程序会输出以下 4 个测试场景的磁场结果，以及不同 Kp 指数下的对比：

| 测试场景 | 位置 (RE) | 说明 |
|---------|-----------|------|
| 磁尾区域 | (-10.0, 0.0, 0.0) | 测试磁尾拉伸磁场 |
| 日侧同步轨道 | (6.6, 0.0, 0.0) | 地球同步轨道典型位置 |
| 高纬度区域 | (2.0, 0.0, 4.0) | 测试倾斜磁场线 |
| 地面北极点 | (0.0, 0.0, 1.0) | 测试近地面主磁场 |
| Kp 对比 | (-8.0, 2.0, 0.0) | 7 种 Kp 指数下同一位置的磁场变化 |

## 在你的程序中使用

```fortran
program your_program
    use t89c
    implicit none
    real(8) :: R_ecef(3), B_ecef(3), solar_wind(3)
    type(datetime) :: nowtime
    integer :: iopt

    ! 设置时间
    nowtime%year   = 2025
    nowtime%doy    = 180
    nowtime%hour   = 12
    nowtime%minute = 0

    ! 太阳风速度（km/s, GSE 坐标）
    solar_wind = [-400.0, 0.0, 0.0]

    ! Kp 指数选项 (1~7)
    iopt = 4

    ! 位置（ECEF 坐标，单位：米）
    R_ecef = [0.0_8, 7.0_8 * 6371.2d3, 0.0_8]

    ! 计算总磁场 = IGRF + T89c（单位：特斯拉）
    call get_T89c_magnetic(iopt, nowtime, solar_wind, R_ecef, B_ecef)

    print *, 'B = ', B_ecef, ' T'
end program your_program
```

编译：
```bash
gfortran -O2 -o your_program igrf_t89c.f90 t89c.f90 your_program.f90
```

## 模型参数

T89c 模型根据 Kp 指数提供 7 组参数（IOPT = 1~7）：

| IOPT | Kp 范围 | 说明 |
|------|---------|------|
| 1 | 0, 0+ | 地磁宁静期 |
| 2 | 1-, 1, 1+ | 微扰 |
| 3 | 2-, 2, 2+ | 弱扰动 |
| 4 | 3-, 3, 3+ | 中等扰动 |
| 5 | 4-, 4, 4+ | 较强扰动 |
| 6 | 5-, 5, 5+ | 强扰动 |
| 7 | ≥ 6- | 强磁暴 |

## 参考

- Tsyganenko, N. A. (1989). *A magnetospheric magnetic field model with a warped tail current sheet*. Planetary and Space Science, 37(1), 5-20.
- IGRF-14: [https://www.ngdc.noaa.gov/IAGA/vmod/igrf.html](https://www.ngdc.noaa.gov/IAGA/vmod/igrf.html)

## 许可证

MIT License
