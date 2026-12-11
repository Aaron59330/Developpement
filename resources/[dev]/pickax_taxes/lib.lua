-- Fonctions pures (tests : lua5.4 tools/tests/taxes_lib_test.lua)
TaxLib = TaxLib or {}

-- Impôt marginal : chaque tranche { seuil, taux } s'applique à la part du solde comprise entre ce seuil et le suivant.
function TaxLib.wealth(balance, brackets, cap)
    balance = tonumber(balance) or 0
    if balance <= 0 then return 0 end
    local total = 0
    for i, b in ipairs(brackets) do
        local from, rate = b[1], b[2]
        local to = brackets[i + 1] and brackets[i + 1][1] or math.huge
        if balance > from then total = total + (math.min(balance, to) - from) * rate end
    end
    total = math.floor(total)
    if cap and total > cap then total = cap end
    return total
end

-- TVA contenue dans un prix TTC : ttc - ttc / (1 + taux)
function TaxLib.vat(ttc, rate)
    ttc = tonumber(ttc) or 0
    if ttc <= 0 or rate <= 0 then return 0 end
    return math.floor(ttc - ttc / (1 + rate) + 0.5)
end
