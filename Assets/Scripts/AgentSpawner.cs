using UnityEngine;

public class AgentSpawner : MonoBehaviour
{
    [SerializeField] private BoxCollider bounds;
    [SerializeField] private GameObject preyPrefab;
    [SerializeField] private GameObject predatorPrefab;
    [SerializeField] private int preyCount = 5;
    [SerializeField] private int predatorCount = 2;
    [SerializeField] private LayerMask wallMask;
    [SerializeField] private float spawnRadius = 0.5f;


    void Start()
    {
        for (int i = 0; i < preyCount; i++)
        {
            Vector3 spawnPos = GetSafeSpawnPosition();
            Instantiate(preyPrefab, spawnPos, Quaternion.identity);
        }

        for (int i = 0; i < predatorCount; i++)
        {
            Vector3 spawnPos = GetSafeSpawnPosition();
            Instantiate(predatorPrefab, spawnPos, Quaternion.identity);
        }
    }
    Vector3 GetRandomPosition()
    {
        Vector3 center = bounds.center + bounds.transform.position;
        Vector3 size = bounds.size;

        float x = Random.Range(center.x - size.x / 2f, center.x + size.x / 2f);
        float z = Random.Range(center.z - size.z / 2f, center.z + size.z / 2f);

        return new Vector3(x, 0f, z);
    }

    Vector3 GetSafeSpawnPosition()
    {
        for (int i = 0; i < 20; i++) // retry limit
        {
            Vector3 pos = GetRandomPosition();

            // check if inside wall
            if (!Physics.CheckSphere(pos, spawnRadius, wallMask))
            {
                return pos;
            }
        }

        // fallback 
        return GetRandomPosition();
    }
}
