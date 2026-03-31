# Автоматическая генерация кода на C/C++ из MATLAB-функций

Для генерации кода были использованы команды:

```
# FHTI (половинная загрузка)
codegen fhti -args {coder.typeof(0,[512,1],[1,0]), coder.typeof(0,[1,1])}

# FHT (полная загрузка)
codegen fht -args {coder.typeof(0,[1024,1],[1,0]), coder.typeof(0,[1,1])}
```