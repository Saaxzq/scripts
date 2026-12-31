"""Gera uma base FICTÍCIA de chamados de TI para fins de estudo e portfólio."""

import random
from datetime import datetime, timedelta
from pathlib import Path

import pandas as pd

random.seed(42)

QTD_CHAMADOS = 1800
INICIO = datetime(2026, 1, 1)
FIM = datetime(2026, 12, 15)

CATEGORIAS = {
    "Acesso / Active Directory": 0.22,
    "Hardware": 0.18,
    "Software": 0.17,
    "Rede / Conectividade": 0.13,
    "E-mail / Office 365": 0.12,
    "Impressora": 0.10,
    "Videoconferência (Teams Rooms)": 0.08,
}

PRIORIDADES = {
    "P1 - Crítica": (0.05, 4),
    "P2 - Alta": (0.20, 8),
    "P3 - Média": (0.50, 24),
    "P4 - Baixa": (0.25, 72),
}

CANAIS = {"Portal": 0.45, "Telefone": 0.20, "E-mail": 0.20, "Presencial": 0.15}
SETORES = ["Financeiro", "RH", "Jurídico", "Operações", "Engenharia", "Comercial", "Diretoria"]
TECNICOS = {
    "Ana Souza": "N1",
    "Bruno Lima": "N1",
    "Carla Mendes": "N1",
    "Diego Rocha": "N1",
    "Elisa Santos": "N2",
    "Felipe Araújo": "N2",
}

RESOLUCAO_BASE_H = {
    "Acesso / Active Directory": 2,
    "Hardware": 14,
    "Software": 6,
    "Rede / Conectividade": 8,
    "E-mail / Office 365": 3,
    "Impressora": 5,
    "Videoconferência (Teams Rooms)": 10,
}


def sortear(pesos: dict) -> str:
    return random.choices(list(pesos), weights=list(pesos.values()))[0]


def data_abertura_aleatoria() -> datetime:
    while True:
        dia = INICIO + timedelta(days=random.randint(0, (FIM - INICIO).days))
        if dia.weekday() >= 5 and random.random() > 0.08:
            continue
        if dia.weekday() == 0 or random.random() > 0.15:
            break
    hora = random.choices(range(7, 19), weights=[2, 9, 10, 8, 6, 3, 6, 7, 6, 5, 3, 1])[0]
    return dia.replace(hour=hora, minute=random.randint(0, 59))


def gerar() -> pd.DataFrame:
    linhas = []
    for i in range(1, QTD_CHAMADOS + 1):
        categoria = sortear(CATEGORIAS)
        prioridade = random.choices(list(PRIORIDADES), weights=[p[0] for p in PRIORIDADES.values()])[0]
        sla_h = PRIORIDADES[prioridade][1]
        tecnico = random.choice(list(TECNICOS))
        nivel = TECNICOS[tecnico]
        abertura = data_abertura_aleatoria()

        fator_prioridade = {4: 0.4, 8: 0.6, 24: 1.0, 72: 1.8}[sla_h]
        tempo_h = round(random.expovariate(1 / (RESOLUCAO_BASE_H[categoria] * fator_prioridade)) + 0.25, 2)

        aberto = abertura > FIM - timedelta(days=10) and random.random() < 0.35
        fechamento = None if aberto else abertura + timedelta(hours=tempo_h)

        linhas.append(
            {
                "id_chamado": f"INC{i:06d}",
                "data_abertura": abertura,
                "data_fechamento": fechamento,
                "categoria": categoria,
                "prioridade": prioridade,
                "sla_horas": sla_h,
                "canal": sortear(CANAIS),
                "setor": random.choice(SETORES),
                "tecnico": tecnico,
                "nivel": nivel,
                "status": "Aberto" if aberto else "Fechado",
                "tempo_resolucao_h": None if aberto else tempo_h,
                "satisfacao": None if aberto else random.choices([1, 2, 3, 4, 5], weights=[3, 5, 12, 35, 45])[0],
            }
        )

    df = pd.DataFrame(linhas).sort_values("data_abertura").reset_index(drop=True)
    df["dentro_sla"] = df["tempo_resolucao_h"].le(df["sla_horas"]).where(df["status"] == "Fechado")
    return df


if __name__ == "__main__":
    pasta = Path(__file__).resolve().parent / "dados"
    pasta.mkdir(exist_ok=True)
    df = gerar()
    df.to_csv(pasta / "chamados.csv", index=False, encoding="utf-8-sig", sep=";", decimal=",")
    try:
        df.to_excel(pasta / "chamados.xlsx", index=False)
    except ImportError:
        print("openpyxl não instalado: gerado só o CSV")
    print(f"{len(df)} chamados gerados em {pasta}")
