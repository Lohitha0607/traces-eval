#!/bin/bash
# Hidden grader = the dataset's strict grader (FAIL_TO_PASS tests).
mkdir -p /logs/verifier
cd /workspace/pyapacheatlas
cat > test_fail_to_pass.py <<'PYTEST'
import pytest
import json
from unittest.mock import Mock, patch
from pyapacheatlas.core.client import AtlasClient
from pyapacheatlas.auth.base import AtlasAuthBase


class TestUploadTypedefsForceUpdate:
    """Test the upload_typedefs method with force_update=True."""

    @patch('requests.post')
    @patch('requests.put')
    def test_force_update_false_calls_post_only(self, mock_put, mock_post):
        """When force_update=False, only POST should be called."""
        client = AtlasClient("http://example.com")
        mock_auth = Mock(spec=AtlasAuthBase)
        mock_auth.get_authentication_headers.return_value = {}
        client.authentication = mock_auth

        mock_post.return_value.status_code = 200
        mock_post.return_value.text = '{"entityDefs": []}'

        typedefs = {"entityDefs": [{"name": "NewType", "category": "ENTITY"}]}
        result = client.upload_typedefs(typedefs, force_update=False)

        # Assert POST called once with correct endpoint and payload
        assert mock_post.call_count == 1
        call_args = mock_post.call_args
        assert call_args[0][0] == "http://example.com/types/typedefs"
        assert call_args[1]['json'] == typedefs
        # PUT should not be called
        assert mock_put.call_count == 0

    @patch('requests.post')
    @patch('requests.put')
    @patch.object(AtlasClient, '_get_typedefs_header')
    def test_force_update_true_mixed_batch(self, mock_get_headers, mock_put, mock_post):
        """When force_update=True, split new and existing, POST then PUT."""
        client = AtlasClient("http://example.com")
        mock_auth = Mock(spec=AtlasAuthBase)
        mock_auth.get_authentication_headers.return_value = {}
        client.authentication = mock_auth

        mock_get_headers.return_value = {"entityDefs": ["ExistingType"]}

        mock_post.return_value.status_code = 200
        mock_post.return_value.text = '{"entityDefs": [{"name": "NewType"}]}'

        mock_put.return_value.status_code = 200
        mock_put.return_value.text = '{"entityDefs": [{"name": "ExistingType"}]}'

        typedefs = {
            "entityDefs": [
                {"name": "ExistingType", "category": "ENTITY"},
                {"name": "NewType", "category": "ENTITY"}
            ]
        }
        result = client.upload_typedefs(typedefs, force_update=True)

        # Verify _get_typedefs_header called
        assert mock_get_headers.call_count == 1
        # Verify POST called with new_types only
        assert mock_post.call_count == 1
        post_call = mock_post.call_args
        assert post_call[1]['json'] == {"entityDefs": [{"name": "NewType", "category": "ENTITY"}]}
        # Verify PUT called with existing_types only
        assert mock_put.call_count == 1
        put_call = mock_put.call_args
        assert put_call[1]['json'] == {"entityDefs": [{"name": "ExistingType", "category": "ENTITY"}]}
        # Verify merged results
        assert "entityDefs" in result
        assert len(result["entityDefs"]) == 2
        names = {t["name"] for t in result["entityDefs"]}
        assert names == {"ExistingType", "NewType"}

    @patch('requests.post')
    @patch('requests.put')
    @patch.object(AtlasClient, '_get_typedefs_header')
    def test_force_update_true_all_new(self, mock_get_headers, mock_put, mock_post):
        """All types are new, so only POST should be called."""
        client = AtlasClient("http://example.com")
        mock_auth = Mock(spec=AtlasAuthBase)
        mock_auth.get_authentication_headers.return_value = {}
        client.authentication = mock_auth

        mock_get_headers.return_value = {"entityDefs": []}

        mock_post.return_value.status_code = 200
        mock_post.return_value.text = '{"entityDefs": [{"name": "NewType"}]}'

        typedefs = {"entityDefs": [{"name": "NewType", "category": "ENTITY"}]}
        result = client.upload_typedefs(typedefs, force_update=True)

        assert mock_get_headers.call_count == 1
        assert mock_post.call_count == 1
        # PUT should not be called because existing_types is empty
        assert mock_put.call_count == 0

    @patch('requests.post')
    @patch('requests.put')
    @patch.object(AtlasClient, '_get_typedefs_header')
    def test_force_update_true_all_existing(self, mock_get_headers, mock_put, mock_post):
        """All types exist, so only PUT should be called."""
        client = AtlasClient("http://example.com")
        mock_auth = Mock(spec=AtlasAuthBase)
        mock_auth.get_authentication_headers.return_value = {}
        client.authentication = mock_auth

        mock_get_headers.return_value = {"entityDefs": ["ExistingType"]}

        mock_put.return_value.status_code = 200
        mock_put.return_value.text = '{"entityDefs": [{"name": "ExistingType"}]}'

        typedefs = {"entityDefs": [{"name": "ExistingType", "category": "ENTITY"}]}
        result = client.upload_typedefs(typedefs, force_update=True)

        assert mock_get_headers.call_count == 1
        assert mock_put.call_count == 1
        # POST should not be called because new_types is empty
        assert mock_post.call_count == 0

    @patch('requests.post')
    @patch('requests.put')
    @patch.object(AtlasClient, '_get_typedefs_header')
    def test_force_update_true_multiple_categories(self, mock_get_headers, mock_put, mock_post):
        """Test with entityDefs and relationshipDefs."""
        client = AtlasClient("http://example.com")
        mock_auth = Mock(spec=AtlasAuthBase)
        mock_auth.get_authentication_headers.return_value = {}
        client.authentication = mock_auth

        mock_get_headers.return_value = {
            "entityDefs": ["ExistingEntity"],
            "relationshipDefs": ["ExistingRel"]
        }

        mock_post.return_value.status_code = 200
        mock_post.return_value.text = json.dumps({
            "entityDefs": [{"name": "NewEntity"}],
            "relationshipDefs": [{"name": "NewRel"}]
        })

        mock_put.return_value.status_code = 200
        mock_put.return_value.text = json.dumps({
            "entityDefs": [{"name": "ExistingEntity"}],
            "relationshipDefs": [{"name": "ExistingRel"}]
        })

        typedefs = {
            "entityDefs": [
                {"name": "ExistingEntity", "category": "ENTITY"},
                {"name": "NewEntity", "category": "ENTITY"}
            ],
            "relationshipDefs": [
                {"name": "ExistingRel", "category": "RELATIONSHIP"},
                {"name": "NewRel", "category": "RELATIONSHIP"}
            ]
        }
        result = client.upload_typedefs(typedefs, force_update=True)

        # Verify split correctly
        post_json = mock_post.call_args[1]['json']
        assert post_json == {
            "entityDefs": [{"name": "NewEntity", "category": "ENTITY"}],
            "relationshipDefs": [{"name": "NewRel", "category": "RELATIONSHIP"}]
        }
        put_json = mock_put.call_args[1]['json']
        assert put_json == {
            "entityDefs": [{"name": "ExistingEntity", "category": "ENTITY"}],
            "relationshipDefs": [{"name": "ExistingRel", "category": "RELATIONSHIP"}]
        }
        # Verify merged results
        assert len(result["entityDefs"]) == 2
        assert len(result["relationshipDefs"]) == 2

    @patch('requests.post')
    @patch('requests.put')
    @patch.object(AtlasClient, '_get_typedefs_header')
    def test_force_update_true_error_in_new_stops(self, mock_get_headers, mock_put, mock_post):
        """If POST fails, PUT should not be called."""
        client = AtlasClient("http://example.com")
        mock_auth = Mock(spec=AtlasAuthBase)
        mock_auth.get_authentication_headers.return_value = {}
        client.authentication = mock_auth

        mock_get_headers.return_value = {"entityDefs": ["ExistingType"]}

        mock_post.return_value.status_code = 400
        mock_post.return_value.text = 'Bad Request'

        typedefs = {
            "entityDefs": [
                {"name": "ExistingType", "category": "ENTITY"},
                {"name": "NewType", "category": "ENTITY"}
            ]
        }
        with pytest.raises(Exception) as exc:
            client.upload_typedefs(typedefs, force_update=True)

        assert mock_post.call_count == 1
        assert mock_put.call_count == 0


if __name__ == "__main__":
    pytest.main(["-v", __file__])
PYTEST
python -m pytest -q 'test_fail_to_pass.py::TestUploadTypedefsForceUpdate::test_force_update_true_mixed_batch' 'test_fail_to_pass.py::TestUploadTypedefsForceUpdate::test_force_update_true_multiple_categories' 'test_fail_to_pass.py::TestUploadTypedefsForceUpdate::test_force_update_true_error_in_new_stops' > /logs/verifier/pytest.txt 2>&1
if [ $? -eq 0 ]; then echo 1 > /logs/verifier/reward.txt; else echo 0 > /logs/verifier/reward.txt; fi
tail -5 /logs/verifier/pytest.txt
