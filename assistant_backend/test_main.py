import unittest
from unittest.mock import patch

import httpx
from firebase_admin import auth
from google.adk.models import BaseLlm
from google.adk.models.llm_response import LlmResponse
from google.genai import types

import main


class ModelStub(BaseLlm):
    model: str = "gemini-stub"
    metric: str | None = None

    async def generate_content_async(self, llm_request, stream=False):
        if self.metric:
            part = types.Part.from_function_call(
                name="consultar_metrica", args={"metrica": self.metric}
            )
        else:
            part = types.Part.from_text(text="Hay 999 registros.")
        yield LlmResponse(
            content=types.Content(role="model", parts=[part]),
            usage_metadata=types.GenerateContentResponseUsageMetadata(
                prompt_token_count=1, candidates_token_count=1, total_token_count=2
            ),
        )


def question(pending_requests=2):
    return {
        "question": "¿Qué falta aprobar?",
        "snapshot": {
            "pending_requests": pending_requests,
            "pending_purchases": 1,
            "low_stock_count": 1,
            "low_stock_examples": [{"name": "Lentes", "stock": 8, "minimum": 10}],
            "payable": 0,
            "inventory_accuracy": None,
        },
    }


class MetricsApiTest(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.client = httpx.AsyncClient(
            transport=httpx.ASGITransport(app=main.app), base_url="http://test"
        )
        self.addAsyncCleanup(self.client.aclose)
        allowlist = patch.object(main, "manager_uids", frozenset({"manager"}))
        self.addCleanup(allowlist.stop)
        allowlist.start()
        self.headers = {"Authorization": "Bearer test-token"}

    async def test_access_requires_verified_manager(self):
        path = "/metrics/ask"
        with patch.object(main, "ask_agent") as ask_agent:
            response = await self.client.post(path, json=question())
            self.assertEqual(response.status_code, 401)
            with patch.object(auth, "verify_id_token", side_effect=auth.InvalidIdTokenError("invalid")):
                result = await self.client.post(path, json=question(), headers=self.headers)
                self.assertEqual(result.status_code, 401)
            with patch.object(auth, "verify_id_token", return_value={"uid": "operario"}):
                result = await self.client.post(path, json=question(), headers=self.headers)
                self.assertEqual(result.status_code, 403)
            ask_agent.assert_not_called()

    async def test_adk_tool_uses_current_snapshot_for_each_request(self):
        with (
            patch.object(auth, "verify_id_token", return_value={"uid": "manager"}),
            patch.object(main.agent, "model", ModelStub(metric="aprobaciones")),
        ):
            for count in (2, 1, 0):
                result = await self.client.post(
                    "/metrics/ask", json=question(count), headers=self.headers
                )
                self.assertEqual(result.status_code, 200, result.text)
                self.assertEqual(result.json()["metric"], "aprobaciones")
                self.assertIn(f"Requerimientos por aprobar: {count}.", result.json()["text"])

    async def test_zero_unavailable_and_product_examples(self):
        for metric, expected in (
            ("stock_bajo", "Lentes: 8 disponibles, mínimo 10"),
            ("saldo_por_pagar", "S/ 0.00"),
            ("exactitud_inventario", "No hay conteos"),
        ):
            with (
                patch.object(auth, "verify_id_token", return_value={"uid": "manager"}),
                patch.object(main.agent, "model", ModelStub(metric=metric)),
            ):
                result = await self.client.post(
                    "/metrics/ask", json=question(), headers=self.headers
                )
                self.assertEqual(result.status_code, 200, result.text)
                self.assertEqual(result.json()["metric"], metric)
                self.assertIn(expected, result.json()["text"])

    async def test_model_text_without_tool_cannot_report_a_metric(self):
        with (
            patch.object(auth, "verify_id_token", return_value={"uid": "manager"}),
            patch.object(main.agent, "model", ModelStub()),
        ):
            result = await self.client.post("/metrics/ask", json=question(), headers=self.headers)
            self.assertEqual(result.status_code, 200, result.text)
            self.assertIsNone(result.json()["metric"])
            self.assertNotIn("999", result.json()["text"])


if __name__ == "__main__":
    unittest.main()
