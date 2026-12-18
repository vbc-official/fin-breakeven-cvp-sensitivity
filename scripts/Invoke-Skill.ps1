<#
.SYNOPSIS
PowerShell runner for standalone skill repository fin-breakeven-cvp-sensitivity.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fin-breakeven-cvp-sensitivity'
)

$ErrorActionPreference = 'Stop'
$SkillId = '229'
$SkillSlug = 'fin-breakeven-cvp-sensitivity'
$RepoUrl = 'https://github.com/vbc-official/fin-breakeven-cvp-sensitivity.git'

$RequiredInputs = @(
    @{ Field = 'Tổng định phí (Fixed Costs)'; Detail = 'Tiền thuê mặt bằng, lương cứng quản lý, khấu hao TSCĐ, chi phí cố định văn phòng, lãi vay cố định theo kỳ.' },
    @{ Field = 'Giá bán đơn vị (Selling Price)'; Detail = 'Đơn giá bán thuần (chưa gồm VAT, đã trừ chiết khấu thương mại bình quân) của từng dòng sản phẩm.' },
    @{ Field = 'Biến phí đơn vị (Variable Cost)'; Detail = 'Giá vốn nhập hàng/nguyên vật liệu, bao bì, vận chuyển, hoa hồng bán hàng, phí thanh toán trên 1 đơn vị.' },
    @{ Field = 'Cơ cấu doanh thu (Sales Mix)'; Detail = 'Tỷ trọng đóng góp của từng nhóm sản phẩm/dịch vụ nếu doanh nghiệp kinh doanh đa mặt hàng.' }
)
$Checklist = @(
    'Bảng tính Điểm hòa vốn (Break-Even Model) cho từng sản phẩm và hợp nhất toàn doanh nghiệp.',
    'Biểu đồ CVP (Đường Tổng doanh thu cắt đường Tổng chi phí) thể hiện rõ vùng Lỗ và vùng Lãi.',
    'Ma trận phân tích độ nhạy Giá bán - Sản lượng - Chi phí (Sensitivity Table).',
    'Bảng chỉ tiêu KPI hòa vốn quy đổi theo ngày/tuần cho bộ phận kinh doanh hoặc quản lý cửa hàng.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Phân tích Điểm hòa vốn (Break-Even) và độ nhạy giá-sản lượng-chi phí'
            Category = 'Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
