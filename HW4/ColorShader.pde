public class PhongVertexShader extends VertexShader {
    Vector4[][] main(Object[] attribute, Object[] uniform) {
        Vector3[] aVertexPosition = (Vector3[]) attribute[0];
        Vector3[] aVertexNormal = (Vector3[]) attribute[1];
        Matrix4 MVP = (Matrix4) uniform[0];
        Matrix4 M = (Matrix4) uniform[1];
        Vector4[] gl_Position = new Vector4[3]; //畫面上的位置
        Vector4[] w_position = new Vector4[3]; // 世界座標
        Vector4[] w_normal = new Vector4[3];

        for (int i = 0; i < gl_Position.length; i++) {
            gl_Position[i] = MVP.mult(aVertexPosition[i].getVector4(1.0));
            w_position[i] = M.mult(aVertexPosition[i].getVector4(1.0));
            w_normal[i] = M.mult(aVertexNormal[i].getVector4(0.0));
        }

        Vector4[][] result = { gl_Position, w_position, w_normal };

        return result;
    }
}

public class TextureVertexShader extends VertexShader {
    Vector4[][] main(Object[] attribute, Object[] uniform) {
        Vector3[] aVertexPosition = (Vector3[]) attribute[0];
        Vector3[] aVertexNormal = (Vector3[]) attribute[1];
        Vector3[] aTextureCoordinate = (Vector3[]) attribute[2];
        Matrix4 MVP = (Matrix4) uniform[0];
        Matrix4 M = (Matrix4) uniform[1];
        Vector4[] gl_Position = new Vector4[3];
        Vector4[] w_position = new Vector4[3];
        Vector4[] w_normal = new Vector4[3];
        Vector4[] textureCoordinate = new Vector4[3];

        for (int i = 0; i < gl_Position.length; i++) {
            gl_Position[i] = MVP.mult(aVertexPosition[i].getVector4(1.0));
            w_position[i] = M.mult(aVertexPosition[i].getVector4(1.0));
            w_normal[i] = M.mult(aVertexNormal[i].getVector4(0.0));
            textureCoordinate[i] = aTextureCoordinate[i].getVector4(1.0);
        }

        Vector4[][] result = { gl_Position, w_position, w_normal, textureCoordinate };
        return result;
    }
}

public class TextureFragmentShader extends FragmentShader {
    PImage texture;
    PhongFragmentShader phongShader = new PhongFragmentShader();
    boolean flipV = false;

    TextureFragmentShader(PImage texture) {
        this.texture = texture;
    }

    Vector4 main(Object[] varying) {
        Vector3 position = (Vector3) varying[0];
        Vector3 w_position = (Vector3) varying[1];
        Vector3 w_normal = (Vector3) varying[2];
        Vector3 uv = (Vector3) varying[3];
        Vector3 albedo = (Vector3) varying[4];
        Vector3 kdksm = (Vector3) varying[5];

        float u = uv.x - floor(uv.x);
        float v = uv.y - floor(uv.y);
        int x = min(texture.width - 1, int(u * texture.width));
        float sampleV = flipV ? 1.0f - v : v;
        int y = min(texture.height - 1, int(sampleV * texture.height));
        color texel = texture.pixels[y * texture.width + x];
        Vector3 textureColor = new Vector3(red(texel) / 255.0, green(texel) / 255.0, blue(texel) / 255.0);
        Vector3 texturedAlbedo = textureColor.product(albedo);

        return phongShader.main(new Object[] { position, w_position, w_normal, texturedAlbedo, kdksm });
    }
}

public class PhongFragmentShader extends FragmentShader {
    Vector4 main(Object[] varying) {
        Vector3 position = (Vector3) varying[0]; // 螢幕座標
        Vector3 w_position = (Vector3) varying[1]; // 世界座標
        Vector3 w_normal = (Vector3) varying[2]; // 世界座標法線 (已經呼叫做過barycentric)
        Vector3 albedo = (Vector3) varying[3]; // 材質基礎顏色
        Vector3 kdksm = (Vector3) varying[4]; // x 是 Kd：漫反射係數 ； y 是 Ks：鏡面反射係數 ； z 是 m：高光的集中程度；數值越大，高光通常越小、越銳利
        Light light = basic_light; //包含 intensity, position, light_color等等
        Camera cam = main_camera; 

        // TODO HW4
        // In this section, we have passed in all the variables you need.
        // Please use these variables to calculate the result of Phong shading
        // for that point and return it to GameObject for rendering
        
        float ka = 0.3; // 我不是很確定這個參數為什麼沒有提供
        Vector3 lightColor = Vector3.mult(light.intensity, light.light_color); 
        
        w_normal.normalize(); // 讓他變成長度為1

        // 算指向光源的向量 L 與指向相機的向量 V
        Vector3 L = Vector3.sub(light.transform.position, w_position).unit_vector();
        Vector3 V = Vector3.sub(cam.transform.position, w_position).unit_vector();


        // 1. Ambient light
        Vector3 ambient = Vector3.mult(ka, lightColor);

        // 2. Diffuse light //同時要確保dot不是負值
        Vector3 diffuse = Vector3.mult(kdksm.x, Vector3.mult(max(0.0f,Vector3.dot(w_normal, L)), lightColor));

        // 3. Specular light

        // 反射向量 R = 2 * (w_normal·L) * w_normal - L
        float nDotL = max(0.0, Vector3.dot(w_normal, L));//避免是負值
        Vector3 R = Vector3.sub(Vector3.mult(2.0f * nDotL, w_normal), L).unit_vector();
        
        float specAngle = max(0.0f, Vector3.dot(R, V)); // 夾角就是反射向量跟相機向量夾角，要避免是負值
        float spec = pow(specAngle, kdksm.z);
        Vector3 specular = Vector3.mult(kdksm.y * spec, lightColor);

        // ambient & diffuse 要再另外乘入物體顏色
        Vector3 finalColor = Vector3.add(ambient.product(albedo), Vector3.add(diffuse.product(albedo), specular));

        return new Vector4(finalColor.x, finalColor.y, finalColor.z, 1.0); // r,g,b,1(透明度)
    }
}

public class FlatVertexShader extends VertexShader {
    Vector4[][] main(Object[] attribute, Object[] uniform) {
        Vector3[] aVertexPosition = (Vector3[]) attribute[0];
        Matrix4 MVP = (Matrix4) uniform[0];
        Matrix4 M = (Matrix4) uniform[1];
        Vector4[] gl_Position = new Vector4[3]; //畫面上的位置

        // TODO HW4
        // Here you have to complete Flat shading.
        // We have instantiated the relevant Material, and you may be missing some
        // variables.
        // Please refer to the templates of Phong Material and Phong Shader to complete
        // this part.

        // Note: Here the first variable must return the position of the vertex.
        // Subsequent variables will be interpolated and passed to the fragment shader.
        // The return value must be a Vector4.

        Vector4[] w_position = new Vector4[3]; // 世界座標
        Vector4[] w_normal = new Vector4[3];



        for (int i = 0; i < gl_Position.length; i++) {
            gl_Position[i] = MVP.mult(aVertexPosition[i].getVector4(1.0));
            w_position[i] = M.mult(aVertexPosition[i].getVector4(1.0));
        }

        //取得世界座標後計算三角形面的法向量
        Vector3[] w_position_vec3 = new Vector3[3];
        for (int i = 0; i < w_position.length; i++) {
            w_position_vec3[i] = w_position[i].xyz();
        }
        Vector3 normal = Vector3.cross(Vector3.sub(w_position_vec3[1], w_position_vec3[0]), Vector3.sub(w_position_vec3[2], w_position_vec3 [0])).unit_vector();

        for (int i = 0; i < gl_Position.length; i++) {
            w_normal[i] = normal.getVector4(0.0);
        }

        Vector4[][] result = { gl_Position, w_position, w_normal };
        return result;
    }
}

public class FlatFragmentShader extends FragmentShader {
    Vector4 main(Object[] varying) {
        Vector3 position = (Vector3) varying[0];
        // TODO HW4
        // Here you have to complete Flat shading.
        // We have instantiated the relevant Material, and you may be missing some
        // variables.
        // Please refer to the templates of Phong Material and Phong Shader to complete
        // this part.

        // Note : In the fragment shader, the first 'varying' variable must be its
        // screen position.
        // Subsequent variables will be received in order from the vertex shader.
        // Additional variables needed will be passed by the material later.
        
        Vector3 w_position = (Vector3) varying[1]; // 世界座標
        Vector3 w_normal = (Vector3) varying[2]; // 世界座標法線 (已經呼叫做過barycentric)
        Vector3 albedo = (Vector3) varying[3]; // 材質基礎顏色
        Vector3 kdksm = (Vector3) varying[4]; // x 是 Kd：漫反射係數 ； y 是 Ks：鏡面反射係數 ； z 是 m：高光的集中程度；數值越大，高光通常越小、越銳利
        Light light = basic_light; //包含 intensity, position, light_color等等
        Camera cam = main_camera; 

        // TODO HW4
        // In this section, we have passed in all the variables you need.
        // Please use these variables to calculate the result of Phong shading
        // for that point and return it to GameObject for rendering
        
        float ka = 0.3; // 我不是很確定這個參數為什麼沒有提供
        Vector3 lightColor = Vector3.mult(light.intensity, light.light_color); 
        
        w_normal.normalize(); // 讓他變成長度為1

        // 算指向光源的向量 L 與指向相機的向量 V
        Vector3 L = Vector3.sub(light.transform.position, w_position).unit_vector();
        Vector3 V = Vector3.sub(cam.transform.position, w_position).unit_vector();


        // 1. Ambient light
        Vector3 ambient = Vector3.mult(ka, lightColor);

        // 2. Diffuse light //同時要確保dot不是負值
        Vector3 diffuse = Vector3.mult(kdksm.x, Vector3.mult(max(0.0f,Vector3.dot(w_normal, L)), lightColor));

        // 3. Specular light

        // 反射向量 R = 2 * (w_normal·L) * w_normal - L
        float nDotL = max(0.0, Vector3.dot(w_normal, L));//避免是負值
        Vector3 R = Vector3.sub(Vector3.mult(2.0f * nDotL, w_normal), L).unit_vector();
        
        float specAngle = max(0.0f, Vector3.dot(R, V)); // 夾角就是反射向量跟相機向量夾角，要避免是負值
        float spec = pow(specAngle, kdksm.z);
        Vector3 specular = Vector3.mult(kdksm.y * spec, lightColor);

        // ambient & diffuse 要再另外乘入物體顏色
        Vector3 finalColor = Vector3.add(ambient.product(albedo), Vector3.add(diffuse.product(albedo), specular));

        return new Vector4(finalColor.x, finalColor.y, finalColor.z, 1.0); // r,g,b,1(透明度)
    }
}

public class GouraudVertexShader extends VertexShader {
    Vector4[][] main(Object[] attribute, Object[] uniform) {
        Vector3[] aVertexPosition = (Vector3[]) attribute[0];
        Vector3[] aVertexNormal = (Vector3[]) attribute[1];
        Matrix4 MVP = (Matrix4) uniform[0];
        Matrix4 M = (Matrix4) uniform[1];
        Vector4[] gl_Position = new Vector4[3];
        Vector4[] vertexColor = new Vector4[3];
        Vector3[] w_position = new Vector3[3]; // 世界座標
        Vector3[] w_normal = new Vector3[3];

        for (int i = 0; i < gl_Position.length; i++) {
            gl_Position[i] = MVP.mult(aVertexPosition[i].getVector4(1.0));
            w_position[i] = M.mult(aVertexPosition[i].getVector4(1.0)).xyz();
            w_normal[i] = M.mult(aVertexNormal[i].getVector4(0.0)).xyz().unit_vector();
            
            Vector3 albedo = (Vector3) attribute[2]; // 材質基礎顏色
            Vector3 kdksm = (Vector3) attribute[3]; // x 是 Kd：漫反射係數 ； y 是 Ks：鏡面反射係數 ； z 是 m：高光的集中程度；數值越大，高光通常越小、越銳利
            Light light = basic_light; //包含 intensity, position, light_color等等
            Camera cam = main_camera; 

            // TODO HW4
            // In this section, we have passed in all the variables you need.
            // Please use these variables to calculate the result of Phong shading
            // for that point and return it to GameObject for rendering
            
            float ka = 0.3; // 我不是很確定這個參數為什麼沒有提供
            Vector3 lightColor = Vector3.mult(light.intensity, light.light_color); 
            
            w_normal[i].normalize(); // 讓他變成長度為1

            // 算指向光源的向量 L 與指向相機的向量 V
            Vector3 L = Vector3.sub(light.transform.position, w_position[i]).unit_vector();
            Vector3 V = Vector3.sub(cam.transform.position, w_position[i]).unit_vector();


            // 1. Ambient light
            Vector3 ambient = Vector3.mult(ka, lightColor);

            // 2. Diffuse light //同時要確保dot不是負值
            Vector3 diffuse = Vector3.mult(kdksm.x, Vector3.mult(max(0.0f,Vector3.dot(w_normal[i], L)), lightColor));

            // 3. Specular light

            // 反射向量 R = 2 * (w_normal·L) * w_normal - L
            float nDotL = max(0.0, Vector3.dot(w_normal[i], L));//避免是負值
            Vector3 R = Vector3.sub(Vector3.mult(2.0f * nDotL, w_normal[i]), L).unit_vector();
            
            float specAngle = max(0.0f, Vector3.dot(R, V)); // 夾角就是反射向量跟相機向量夾角，要避免是負值
            float spec = pow(specAngle, kdksm.z);
            Vector3 specular = Vector3.mult(kdksm.y * spec, lightColor);

            // ambient & diffuse 要再另外乘入物體顏色
            Vector3 finalColor = Vector3.add(ambient.product(albedo), Vector3.add(diffuse.product(albedo), specular));

            vertexColor[i] = new Vector4(finalColor.x, finalColor.y, finalColor.z, 1.0); // r,g,b,1(透明度)
        }


        // Gouraud shading 是將vertex的顏色計算好後，傳給fragment shader去做插值，所以這裡要回傳vertexColor
        Vector4[][] result = { gl_Position, vertexColor };





        return result;
    }
}

public class GouraudFragmentShader extends FragmentShader {
    Vector4 main(Object[] varying) {
        //  varying[0] = position
        //  varying[1] = 插值後的顏色
    
        Vector3 position = (Vector3) varying[0]; // 螢幕座標
        Vector3 resultColor = (Vector3) varying[1]; // 插值後的顏色

        // TODO HW4
        // Here you have to complete Gouraud shading.
        // We have instantiated the relevant Material, and you may be missing some
        // variables.
        // Please refer to the templates of Phong Material and Phong Shader to complete
        // this part.

        // Note : In the fragment shader, the first 'varying' variable must be its
        // screen position.
        // Subsequent variables will be received in order from the vertex shader.
        // Additional variables needed will be passed by the material later.

        return new Vector4(resultColor.x, resultColor.y, resultColor.z, 1.0);
    }
}
