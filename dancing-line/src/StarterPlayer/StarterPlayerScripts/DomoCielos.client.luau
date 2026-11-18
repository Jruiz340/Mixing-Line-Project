-- Arranca el cliente del cielo del domo. LineClient puede require el mismo módulo para los enganches
-- (lobby(on), reaplicar(), tieneMusica(), volumen(v)): ver PLAN_DOMO.md, "Enganches en LineClient".
require(script.Parent:WaitForChild("DomoCielosCliente")).start()
