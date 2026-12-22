public abstract class Material {
    Vector3 albedo = new Vector3(0.9, 0.9, 0.9);
    Shader shader;

    Material() {
        // TODO HW4
        // In the Material, pass the relevant attribute variables and uniform variables
        // you need.
        // In the attribute variables, include relevant variables about vertices,
        // and in the uniform, pass other necessary variables.
        // Please note that a Material will be bound to the corresponding Shader.
    }

    abstract Vector4[][] vertexShader(Triangle triangle, Matrix4 M);

    abstract Vector4 fragmentShader(Vector3 position, Vector4[] varing);

    void attachShader(Shader s) {
        shader = s;
    }
}

public class DepthMaterial extends Material {
    DepthMaterial() {
        shader = new Shader(new DepthVertexShader(), new DepthFragmentShader());
    }

    Vector4[][] vertexShader(Triangle triangle, Matrix4 M) {
        Matrix4 MVP = main_camera.Matrix().mult(M);
        Vector3[] position = triangle.verts;
        Vector4[][] r = shader.vertex.main(new Object[] { position }, new Object[] { MVP });
        return r;
    }

    Vector4 fragmentShader(Vector3 position, Vector4[] varing) {
        return shader.fragment.main(new Object[] { position });
    }
}

public class PhongMaterial extends Material {
    Vector3 Ka = new Vector3(0.3, 0.3, 0.3);
    float Kd = 0.5;
    float Ks = 0.5;
    float m = 20;

    PhongMaterial() {
        shader = new Shader(new PhongVertexShader(), new PhongFragmentShader());
    }

    Vector4[][] vertexShader(Triangle triangle, Matrix4 M) {
        Matrix4 MVP = main_camera.Matrix().mult(M);
        Vector3[] position = triangle.verts;
        Vector3[] normal = triangle.normal;
        Vector4[][] r = shader.vertex.main(new Object[] { position, normal }, new Object[] { MVP, M });
        return r;
    }

    Vector4 fragmentShader(Vector3 position, Vector4[] varing) {

        return shader.fragment
                .main(new Object[] { position, varing[0].xyz(), varing[1].xyz(), albedo, new Vector3(Kd, Ks, m) });
    }

}

public class TextureMaterial extends Material {
    float Kd = 0.5;
    float Ks = 0.5;
    float m = 20;
    boolean warnedMissingUV = false;
    boolean flipV = false;
    TextureFragmentShader textureFragmentShader;

    TextureMaterial() {
        this("Textures/Checkerboard.png");
    }

    TextureMaterial(String texturePath) {
        this(texturePath, false);
    }

    TextureMaterial(String texturePath, boolean flipV) {
        this.flipV = flipV;
        PImage texture = loadImage(texturePath);
        if (texture == null) {
            throw new IllegalStateException("Could not load texture: " + texturePath);
        }
        texture.loadPixels();
        textureFragmentShader = new TextureFragmentShader(texture);
        textureFragmentShader.flipV = flipV;
        shader = new Shader(new TextureVertexShader(), textureFragmentShader);
    }

    void toggleFlipV() {
        flipV = !flipV;
        textureFragmentShader.flipV = flipV;
    }

    Vector4[][] vertexShader(Triangle triangle, Matrix4 M) {
        Matrix4 MVP = main_camera.Matrix().mult(M);
        Vector3[] textureCoordinates = triangle.uvs;

        if (textureCoordinates == null || textureCoordinates.length != 3
                || textureCoordinates[0] == null || textureCoordinates[1] == null || textureCoordinates[2] == null) {
            if (!warnedMissingUV) {
                println("TextureMaterial: mesh is missing UVs; using object-space XY projection.");
                warnedMissingUV = true;
            }
            textureCoordinates = new Vector3[3];
            for (int i = 0; i < textureCoordinates.length; i++) {
                textureCoordinates[i] = new Vector3(triangle.verts[i].x, triangle.verts[i].y, 0);
            }
        }

        Vector4[][] r = shader.vertex.main(
                new Object[] { triangle.verts, triangle.normal, textureCoordinates },
                new Object[] { MVP, M });
        return r;
    }

    Vector4 fragmentShader(Vector3 position, Vector4[] varying) {
        return shader.fragment.main(new Object[] {
                position, varying[0].xyz(), varying[1].xyz(), varying[2].xyz(),
                albedo, new Vector3(Kd, Ks, m)
        });
    }
}

public class FlatMaterial extends Material {
    float Kd = 0.5;
    float Ks = 0.5;
    float m = 20;
    FlatMaterial() {
        shader = new Shader(new FlatVertexShader(), new FlatFragmentShader());
    }

    Vector4[][] vertexShader(Triangle triangle, Matrix4 M) {
        Matrix4 MVP = main_camera.Matrix().mult(M);
        Vector3[] position = triangle.verts;

        // TODO HW4
        // pass the uniform you need into the shader.

        Vector4[][] r = shader.vertex.main(new Object[] { position }, new Object[] { MVP, M });
        return r;
    }

    Vector4 fragmentShader(Vector3 position, Vector4[] varing) {
        return shader.fragment
                .main(new Object[] { position, varing[0].xyz(), varing[1].xyz(), albedo, new Vector3(Kd, Ks, m) });

    }
}

public class GouraudMaterial extends Material {
    float Kd = 0.5;
    float Ks = 0.5;
    float m = 20;
    GouraudMaterial() {
        shader = new Shader(new GouraudVertexShader(), new GouraudFragmentShader());
    }

    Vector4[][] vertexShader(Triangle triangle, Matrix4 M) {
        Matrix4 MVP = main_camera.Matrix().mult(M);
        Vector3[] position = triangle.verts;
        Vector3[] normal = triangle.normal;
        Vector4[][] r = shader.vertex.main(new Object[] { position, normal, albedo, new Vector3(Kd, Ks, m) }, new Object[] { MVP, M });
        return r;
    }

    Vector4 fragmentShader(Vector3 position, Vector4[] varing) {
        return shader.fragment.main(new Object[] { position, varing[0].xyz() });
    }
}

public enum MaterialEnum {
    DM, FM, GM, PM, TM;
}
